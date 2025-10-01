# 📜 Smart Contract Notarization DApp

A digital notary service built on Stacks blockchain where both parties can sign Clarity contracts with secure date stamping and verification.

## 🚀 Features

- **Dual-Party Signatures**: Both parties must sign before notarization ✍️
- **Document Timestamping**: Secure block-height based timestamps ⏰
- **Hash Verification**: Document integrity protection 🔐
- **Notarization Status**: Track document lifecycle 📋
- **Party Management**: Secure party validation and authorization 👥

## 📋 Contract Functions

### Public Functions

#### `create-document`
Creates a new document for notarization
```clarity
(create-document hash title party-a party-b)
```
- `hash`: 32-byte document hash
- `title`: Document title (max 100 characters)
- `party-a`: First party principal
- `party-b`: Second party principal

#### `sign-document`
Signs a document with signature hash
```clarity
(sign-document document-id signature-hash)
```
- `document-id`: Document identifier
- `signature-hash`: 32-byte signature hash

#### `notarize-document`
Notarizes a document after both parties sign
```clarity
(notarize-document document-id)
```
- `document-id`: Document identifier

#### `update-document-title`
Updates document title before notarization
```clarity
(update-document-title document-id new-title)
```

### Read-Only Functions

#### `get-document`
Retrieves complete document information
```clarity
(get-document document-id)
```

#### `get-signature`
Gets signature information for a specific signer
```clarity
(get-signature document-id signer)
```

#### `verify-document-hash`
Verifies document hash integrity
```clarity
(verify-document-hash document-id provided-hash)
```

#### `is-document-notarized`
Checks if document is notarized
```clarity
(is-document-notarized document-id)
```

#### `get-signature-status`
Gets signing status for both parties
```clarity
(get-signature-status document-id)
```

#### `get-document-timeline`
Gets document creation and notarization timeline
```clarity
(get-document-timeline document-id)
```

#### `get-documents-by-party`
Gets all documents for a specific party
```clarity
(get-documents-by-party party)
```

#### `get-notarized-documents`
Gets all notarized documents
```clarity
(get-notarized-documents)
```

## 🔄 Usage Workflow

1. **Create Document** 📄
   ```clarity
   (create-document 0x1234... "Contract Agreement" 'SP1... 'SP2...)
   ```

2. **Party A Signs** ✅
   ```clarity
   (sign-document u1 0xabcd...)
   ```

3. **Party B Signs** ✅
   ```clarity
   (sign-document u1 0xefgh...)
   ```

4. **Notarize Document** 🎯
   ```clarity
   (notarize-document u1)
   ```

5. **Verify Status** 🔍
   ```clarity
   (is-document-notarized u1)
   ```

## 🛡️ Security Features

- **Authorization**: Only document parties can sign
- **Duplicate Protection**: Prevents double-signing
- **Immutability**: Documents cannot be modified after notarization
- **Hash Verification**: Ensures document integrity
- **Blockchain Timestamping**: Tamper-proof timestamps

## 📊 Error Codes

- `u100`: Unauthorized access
- `u101`: Document not found
- `u102`: Already signed by this party
- `u103`: Invalid party configuration
- `u104`: Document already notarized
- `u105`: Both parties must sign before notarization

## 🚀 Development

### Prerequisites
- Clarinet CLI
- Stacks wallet
- Node.js (for testing)

### Setup
```bash
clarinet new notarization-dapp
cd notarization-dapp
```

### Testing
```bash
clarinet test
```

### Deploy
```bash
clarinet deploy
```

## 🎯 Use Cases

- **Legal Contracts**: Dual-party legal agreements 📃
- **Business Agreements**: Partnership contracts 🤝
- **Property Transfers**: Real estate transactions 🏠
- **Insurance Claims**: Claim documentation 📋
- **Academic Records**: Certificate verification 🎓

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://book.clarity-lang.org/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)

---

Made with ❤️ for secure digital notarization
