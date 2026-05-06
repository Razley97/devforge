# Authentication and Authorization Patterns

## JWT Authentication Flow

### Access Token + Refresh Token

```
Client                    Server                    DB
  |--- POST /auth/login --->|                        |
  |    {email, password}    |--- verify password ---->|
  |                         |<-- user record ---------|
  |<-- {accessToken,        |                        |
  |     refreshToken} ------|                        |
  |                         |--- store refresh ------>|
  |                         |    token hash          |
  |                         |                        |
  |--- GET /api/data ------>|                        |
  |    Authorization:       |--- verify JWT           |
  |    Bearer <access>      |    (no DB call)        |
  |<-- {data} --------------|                        |
  |                         |                        |
  |--- POST /auth/refresh ->|                        |
  |    {refreshToken}       |--- verify refresh ----->|
  |<-- {newAccessToken} ----|    token in DB         |
```

### Token Configuration

| Token | Lifetime | Storage | Revocable |
|-------|----------|---------|-----------|
| Access Token | 15 min | Memory (JS variable) | No (short-lived) |
| Refresh Token | 7 days | httpOnly cookie | Yes (DB lookup) |
| API Key | Long-lived | Environment variable | Yes (DB lookup) |

### Implementation

```typescript
// Token generation
import jwt from 'jsonwebtoken'

function generateTokens(user: User) {
  const accessToken = jwt.sign(
    { sub: user.id, role: user.role },
    process.env.JWT_SECRET!,
    { expiresIn: '15m', algorithm: 'RS256' }
  )

  const refreshToken = crypto.randomBytes(64).toString('hex')

  // Store hashed refresh token in DB
  await db.refreshToken.create({
    data: {
      token: await bcrypt.hash(refreshToken, 10),
      userId: user.id,
      expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
    },
  })

  return { accessToken, refreshToken }
}

// Middleware
function requireAuth(req: Request, res: Response, next: NextFunction) {
  const token = req.headers.authorization?.replace('Bearer ', '')
  if (!token) return res.status(401).json({ error: { code: 'UNAUTHORIZED' } })

  try {
    const payload = jwt.verify(token, process.env.JWT_PUBLIC_KEY!, { algorithms: ['RS256'] })
    req.user = payload as TokenPayload
    next()
  } catch {
    return res.status(401).json({ error: { code: 'TOKEN_EXPIRED' } })
  }
}

// Role-based authorization
function authorize(...roles: string[]) {
  return (req: Request, res: Response, next: NextFunction) => {
    if (!roles.includes(req.user.role)) {
      return res.status(403).json({ error: { code: 'FORBIDDEN' } })
    }
    next()
  }
}
```

### Python (FastAPI)

```python
from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer

security = HTTPBearer()

async def get_current_user(credentials = Depends(security)):
    try:
        payload = jwt.decode(credentials.credentials, PUBLIC_KEY, algorithms=["RS256"])
        user = await db.get_user(payload["sub"])
        if not user:
            raise HTTPException(status_code=401)
        return user
    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Token expired")

def require_role(*roles: str):
    async def checker(user = Depends(get_current_user)):
        if user.role not in roles:
            raise HTTPException(status_code=403)
        return user
    return checker

@app.get("/admin/users")
async def list_users(user = Depends(require_role("admin"))):
    return await db.get_all_users()
```

## OAuth 2.0 / OpenID Connect

### Authorization Code Flow (for web apps)

```
User        Client App        Auth Server        Resource Server
 |--- click "Login" --->|                          |
 |                       |--- redirect to auth ---->|
 |<--- login page -------|                          |
 |--- enter creds ------>|                          |
 |                       |<-- redirect + code ------|
 |                       |--- POST /token --------->|
 |                       |    {code, client_secret} |
 |                       |<-- {access_token, -------|
 |                       |     id_token,            |
 |                       |     refresh_token}       |
 |                       |                          |
 |                       |--- GET /api/resource --->|
 |                       |    Bearer <access_token> |
 |                       |<-- {data} ---------------|
```

### Implementation (Next.js + NextAuth)

```typescript
// app/api/auth/[...nextauth]/route.ts
import NextAuth from 'next-auth'
import GoogleProvider from 'next-auth/providers/google'
import CredentialsProvider from 'next-auth/providers/credentials'

export const authOptions = {
  providers: [
    GoogleProvider({
      clientId: process.env.GOOGLE_CLIENT_ID!,
      clientSecret: process.env.GOOGLE_CLIENT_SECRET!,
    }),
    CredentialsProvider({
      credentials: {
        email: { type: 'email' },
        password: { type: 'password' },
      },
      async authorize(credentials) {
        const user = await db.user.findUnique({ where: { email: credentials.email } })
        if (!user) return null
        const valid = await bcrypt.compare(credentials.password, user.passwordHash)
        return valid ? { id: user.id, email: user.email, role: user.role } : null
      },
    }),
  ],
  callbacks: {
    async jwt({ token, user }) {
      if (user) { token.role = user.role }
      return token
    },
    async session({ session, token }) {
      session.user.role = token.role
      return session
    },
  },
}
```

## Session-Based Authentication

### When to Use Sessions vs JWT

| Factor | Sessions | JWT |
|--------|----------|-----|
| Server state | Requires session store (Redis) | Stateless |
| Revocation | Instant (delete session) | Delayed (wait for expiry) |
| Scale | Needs shared session store | No shared state |
| Mobile apps | Awkward (cookies) | Natural (Bearer header) |
| SSR web apps | Natural (cookies) | Needs careful handling |
| Microservices | Requires session service | Self-contained |

### Session Implementation

```typescript
import session from 'express-session'
import RedisStore from 'connect-redis'
import { createClient } from 'redis'

const redisClient = createClient({ url: process.env.REDIS_URL })

app.use(session({
  store: new RedisStore({ client: redisClient }),
  secret: process.env.SESSION_SECRET!,
  resave: false,
  saveUninitialized: false,
  cookie: {
    secure: process.env.NODE_ENV === 'production',
    httpOnly: true,
    sameSite: 'lax',
    maxAge: 24 * 60 * 60 * 1000, // 24 hours
  },
}))
```

## API Key Authentication

For service-to-service or third-party integrations:

```typescript
function requireApiKey(req: Request, res: Response, next: NextFunction) {
  const apiKey = req.headers['x-api-key'] as string
  if (!apiKey) return res.status(401).json({ error: { code: 'API_KEY_REQUIRED' } })

  const keyRecord = await db.apiKey.findFirst({
    where: { keyHash: hashApiKey(apiKey), revokedAt: null },
    include: { owner: true },
  })

  if (!keyRecord) return res.status(401).json({ error: { code: 'INVALID_API_KEY' } })

  // Check scopes
  req.apiClient = keyRecord.owner
  req.scopes = keyRecord.scopes
  next()
}

// Generate API key (show once to user, store hash)
function generateApiKey(): { key: string; hash: string } {
  const key = `sk_${crypto.randomBytes(32).toString('hex')}`
  const hash = crypto.createHash('sha256').update(key).digest('hex')
  return { key, hash }
}
```

## Password Hashing

```typescript
import bcrypt from 'bcrypt'

const SALT_ROUNDS = 12 // minimum 10, recommended 12

async function hashPassword(password: string): Promise<string> {
  return bcrypt.hash(password, SALT_ROUNDS)
}

async function verifyPassword(password: string, hash: string): Promise<boolean> {
  return bcrypt.compare(password, hash)
}
```

```python
from passlib.context import CryptContext

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def hash_password(password: str) -> str:
    return pwd_context.hash(password)

def verify_password(plain: str, hashed: str) -> bool:
    return pwd_context.verify(plain, hashed)
```

## CSRF Protection

For cookie-based auth (sessions), CSRF tokens are mandatory:

```typescript
import csrf from 'csurf'

// Add CSRF protection to session-based routes
app.use('/web', csrf({ cookie: false })) // use session, not cookie

// Expose token to frontend
app.get('/web/csrf-token', (req, res) => {
  res.json({ csrfToken: req.csrfToken() })
})

// Frontend sends token in header
fetch('/web/api/action', {
  method: 'POST',
  headers: { 'X-CSRF-Token': csrfToken },
})
```

For JWT Bearer auth, CSRF is not needed (tokens are not sent automatically by browsers).

## Multi-Factor Authentication (MFA)

```typescript
import { authenticator } from 'otplib'
import QRCode from 'qrcode'

// Setup MFA
async function setupMFA(userId: string) {
  const secret = authenticator.generateSecret()
  const otpauthUrl = authenticator.keyuri(user.email, 'MyApp', secret)
  const qrCode = await QRCode.toDataURL(otpauthUrl)

  // Store secret (encrypted) — don't activate until verified
  await db.user.update({ where: { id: userId }, data: { mfaSecret: encrypt(secret) } })

  return { qrCode, secret }
}

// Verify MFA token
function verifyMFA(token: string, secret: string): boolean {
  return authenticator.verify({ token, secret })
}
```

## Decision Tree

```
Need auth? → Yes
  ├── API-to-API? → API Keys (hashed, scoped, rotatable)
  ├── Mobile app? → JWT (access + refresh tokens)
  ├── SSR Web app? → Sessions (Redis store) OR JWT
  ├── SPA? → JWT (access in memory, refresh in httpOnly cookie)
  ├── Third-party login? → OAuth 2.0 / OIDC (Authorization Code Flow)
  └── Need MFA? → TOTP (authenticator app) > SMS (insecure)
```
