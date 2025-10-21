# SafeReceipt - Digital Receipt & Warranty Archive

## 📱 iOS App + 🔧 Node.js Backend

Un'applicazione completa per la gestione digitale di scontrini e garanzie con supporto cloud, crittografia end-to-end e conformità GDPR.

---

## 🏗️ Architettura

### iOS App (Clean Architecture)
```
Test/
├── Domain/              # Business logic
│   ├── Entities/       # Receipt, User, etc.
│   ├── UseCases/       # Business rules
│   └── Repositories/   # Protocols
├── Data/               # Data layer
│   ├── Repositories/   # Implementations
│   ├── CoreData/       # Local persistence
│   └── Remote/         # API client
├── Presentation/       # UI layer
│   ├── Flows/          # Feature flows
│   ├── Components/     # Reusable UI
│   └── ViewModels/     # MVVM
└── Infrastructure/     # Cross-cutting
    ├── Localization/   # i18n
    ├── Security/       # Encryption
    └── Privacy/        # GDPR
```

### Backend (Node.js/Express)
```
backend/
├── src/
│   ├── config/         # DB, JWT, Logger
│   ├── controllers/    # Request handlers
│   ├── routes/         # API endpoints
│   ├── services/       # Business logic
│   ├── middleware/     # Auth, validation
│   └── database/       # Schema, migrations
└── tests/              # Unit & integration
```

---

## 🚀 Quick Start

### iOS App

#### Requisiti
- Xcode 15.0+
- iOS 18.6+
- Swift 5.9+
- CocoaPods o Swift Package Manager

#### Setup
```bash
cd Test
# Se usi CocoaPods
pod install
open Test.xcworkspace

# Altrimenti
open Test.xcodeproj
```

#### Configurazione
1. Modifica `Bundle Identifier` in `com.yourcompany.safereceipt`
2. Configura Apple Developer Team
3. Abilita capabilities: CloudKit, Push Notifications, In-App Purchase
4. Aggiorna URL API in `APIClient.swift`

#### Build & Run
```bash
# Simulator
⌘ + R in Xcode

# Device
Seleziona device e ⌘ + R
```

---

### Backend

#### Requisiti
- Node.js 18+
- MariaDB 10.6+
- npm 9+

#### Setup Database
```bash
# Installa MariaDB (macOS)
brew install mariadb
brew services start mariadb

# Crea database
mysql -u root -p < backend/src/database/schema.sql
```

#### Setup Backend
```bash
cd backend

# Installa dipendenze
npm install

# Configura environment
cp .env.example .env
# Modifica .env con le tue credenziali
```

#### Configurazione .env
```env
DB_HOST=localhost
DB_USER=safereceipt_user
DB_PASSWORD=your_password
DB_NAME=safereceipt_db

JWT_SECRET=your_super_secret_key_minimum_32_characters
JWT_REFRESH_SECRET=another_secret_key_minimum_32_characters

ENCRYPTION_KEY=32_byte_hex_key_for_aes256_encryption
```

#### Avvia Server
```bash
# Development
npm run dev

# Production
npm start
```

Il server sarà disponibile su `http://localhost:3000`

---

## 🔑 Features Principali

### iOS App
- ✅ **Onboarding** con introduzione features
- ✅ **GDPR Consent** screen conforme EU
- ✅ **Autenticazione** Sign in with Apple + Email/Password
- ✅ **In-App Purchase** subscription mensile/annuale
- ✅ **Dashboard** con statistiche e quick actions
- ✅ **Gestione Scontrini** con OCR (da implementare)
- ✅ **Tracker Garanzie** con notifiche scadenza
- ✅ **Cloud Sync** cifrato end-to-end
- ✅ **Analytics** spese per categoria
- ✅ **Export Dati** GDPR compliant
- ✅ **Localizzazione** Italiano/Inglese (espandibile)
- ✅ **Dark Mode** support
- ✅ **Offline-first** con Core Data

### Backend API
- ✅ **JWT Authentication** con refresh tokens
- ✅ **Encryption** AES-256-GCM per dati sensibili
- ✅ **MariaDB** database relazionale
- ✅ **Rate Limiting** protezione DDoS
- ✅ **GDPR Compliance** export e cancellazione dati
- ✅ **Apple IAP Validation** server-side
- ✅ **Cloud Sync** con conflict resolution
- ✅ **Audit Logging** per compliance
- ✅ **RESTful API** versioned endpoints

---

## 📡 API Endpoints

### Authentication
```
POST   /api/v1/auth/register
POST   /api/v1/auth/login
POST   /api/v1/auth/refresh-token
POST   /api/v1/auth/logout
DELETE /api/v1/auth/account
```

### Receipts
```
GET    /api/v1/receipts
POST   /api/v1/receipts
GET    /api/v1/receipts/:id
PUT    /api/v1/receipts/:id
DELETE /api/v1/receipts/:id
POST   /api/v1/receipts/:id/image
```

### Sync
```
POST   /api/v1/sync/pull
POST   /api/v1/sync/push
GET    /api/v1/sync/status
```

### Subscription
```
POST   /api/v1/subscription/validate
GET    /api/v1/subscription/status
POST   /api/v1/subscription/webhook
```

### GDPR
```
GET    /api/v1/gdpr/export
DELETE /api/v1/gdpr/delete-account
GET    /api/v1/gdpr/consent-history
PUT    /api/v1/gdpr/update-consent
```

---

## 🔒 Security

### Encryption
- **Client-side**: AES-256-GCM per dati receipts
- **Server-side**: Dati cifrati at-rest nel database
- **Transport**: TLS 1.3 per tutte le comunicazioni
- **Keychain**: iOS Keychain per token e chiavi

### Authentication
- **JWT**: Access token (15min) + Refresh token (30 giorni)
- **Password**: bcrypt hashing con salt
- **Biometric**: Face ID/Touch ID per unlock app

### GDPR Compliance
- Consent granulare (essenziali, cloud, analytics, marketing)
- Export completo dati in JSON
- Hard delete con audit log
- Privacy Policy e Terms of Service

---

## 🌍 Localizzazione

Lingue supportate:
- 🇮🇹 Italiano (default)
- 🇬🇧 English

Per aggiungere nuove lingue:
1. Crea `{lang}.lproj/Localizable.strings`
2. Traduci tutte le chiavi
3. Aggiungi lingua in Xcode project settings

---

## 💰 In-App Purchase

### Prodotti
- **Free**: Max 10 scontrini, funzionalità base
- **Premium Monthly**: €4.99/mese
  - Product ID: `com.safereceipt.premium.monthly`
- **Premium Yearly**: €39.99/anno (risparmio 33%)
  - Product ID: `com.safereceipt.premium.yearly`

### Setup
1. Configura prodotti in App Store Connect
2. Implementa StoreKit 2 nell'app
3. Configura webhook Apple Server Notifications V2
4. Aggiungi `APPLE_SHARED_SECRET` nel backend .env

---

## 🧪 Testing

### iOS
```bash
# Unit tests
⌘ + U in Xcode

# UI tests
⌘ + U con UI Test target
```

### Backend
```bash
cd backend
npm test
```

---

## 📦 Deployment

### iOS App
1. Archive in Xcode (Product → Archive)
2. Upload to App Store Connect
3. Submit for review

### Backend
```bash
# Build Docker image (opzionale)
docker build -t safereceipt-api .
docker run -p 3000:3000 safereceipt-api

# Deploy su AWS/DigitalOcean/Heroku
# Configura environment variables
# Setup HTTPS con Let's Encrypt
# Configure reverse proxy (nginx)
```

---

## 📝 TODO

### iOS
- [ ] Implementare OCR con Vision Framework
- [ ] Widget iOS per garanzie in scadenza
- [ ] Live Activities per sync status
- [ ] Siri Shortcuts integration
- [ ] Apple Watch companion app
- [ ] ShareSheet per condivisione receipts

### Backend
- [ ] Implementare S3 upload per immagini
- [ ] Push notifications via APNs
- [ ] Analytics aggregati
- [ ] Admin dashboard
- [ ] Rate limiting per IP
- [ ] Database backups automatici
- [ ] Monitoring e alerting

---

## 🐛 Known Issues

Nessun issue noto al momento.

---

## 📄 License

Proprietario - Tutti i diritti riservati

---

## 👥 Contributors

- Giovanni Catapano - Initial work

---

## 📞 Support

Per supporto: support@safereceipt.com

---

**Made with ❤️ for European consumers**
