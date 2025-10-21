# ArtiVault

> A decentralized platform for managing and verifying digital artwork authenticity on the Stacks blockchain

## Overview

ArtiVault is a smart contract platform built with Clarity that provides a trustless system for authenticating and tracking digital artwork provenance. The platform establishes a three-tier verification system involving contract owners, validated galleries, and artists to ensure the authenticity and proper documentation of digital art pieces.

## Features

- **Gallery Registration & Validation**: Accredited galleries can register on the platform and become validated by the contract owner
- **Artist Management**: Validated galleries can onboard and represent artists
- **Artwork Authentication**: Galleries can authenticate artworks with comprehensive metadata including IPFS storage
- **Provenance Tracking**: Complete history of artwork creation and authentication
- **Decentralized Storage**: Integration with IPFS for immutable artwork storage
- **Transparent Verification**: Public read-only functions for verifying gallery and artwork authenticity

## Architecture

### Roles

1. **Contract Owner**: Platform administrator who validates galleries
2. **Galleries**: Accredited institutions that register artists and authenticate artworks
3. **Artists**: Creators represented by galleries whose works are authenticated

### Data Structures

#### Galleries
```clarity
{
  gallery-name: string-ascii 100,
  accreditation-id: string-ascii 50,
  validated: bool,
  established-at: uint
}
```

#### Artists
```clarity
{
  full-name: string-ascii 100,
  artist-id: string-ascii 50,
  represented-by: principal,
  debuted-at: uint
}
```

#### Artworks
```clarity
{
  artist: principal,
  gallery: principal,
  artwork-type: string-ascii 50,
  title: string-ascii 100,
  medium: string-ascii 100,
  creation-date: uint,
  authentication-date: uint,
  condition: string-ascii 10,
  validated: bool,
  ipfs-hash: string-ascii 100
}
```

## Public Functions

### Gallery Management

#### `register-gallery`
Register a new gallery on the platform.

**Parameters:**
- `gallery-name` (string-ascii 100): Name of the gallery
- `accreditation-id` (string-ascii 50): Unique accreditation identifier

**Returns:** `(ok true)` on success

**Errors:**
- `err-gallery-exists (u102)`: Gallery already registered

**Example:**
```clarity
(contract-call? .artivault register-gallery "Modern Art Gallery" "ACC-2024-001")
```

#### `validate-gallery`
Validate a registered gallery (owner only).

**Parameters:**
- `gallery` (principal): Address of the gallery to validate

**Returns:** `(ok true)` on success

**Errors:**
- `err-owner-only (u100)`: Only contract owner can validate
- `err-gallery-not-found (u103)`: Gallery not registered

**Example:**
```clarity
(contract-call? .artivault validate-gallery 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Artist Management

#### `register-artist`
Register an artist (validated galleries only).

**Parameters:**
- `artist` (principal): Address of the artist
- `full-name` (string-ascii 100): Artist's full name
- `artist-id` (string-ascii 50): Unique artist identifier

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-gallery (u109)`: Caller is not a validated gallery

**Example:**
```clarity
(contract-call? .artivault register-artist 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  "Jane Doe"
  "ART-2024-001")
```

### Artwork Authentication

#### `authenticate-artwork`
Authenticate a new artwork (validated galleries only).

**Parameters:**
- `artist` (principal): Address of the artist
- `artwork-type` (string-ascii 50): Type/category of artwork
- `title` (string-ascii 100): Title of the artwork
- `medium` (string-ascii 100): Medium used (e.g., "Digital", "Oil on Canvas")
- `authentication-date` (uint): Date of authentication
- `condition` (string-ascii 10): Condition rating (e.g., "Mint", "Excellent")
- `ipfs-hash` (string-ascii 100): IPFS content hash

**Returns:** `(ok artwork-id)` - Returns the newly created artwork ID

**Errors:**
- `err-not-gallery (u109)`: Caller is not a validated gallery
- `err-artist-not-found (u104)`: Artist not registered

**Example:**
```clarity
(contract-call? .artivault authenticate-artwork
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  "Digital"
  "Sunset Dreams"
  "Digital Art - 4K"
  u1640995200
  "Mint"
  "QmX8f9Kj2H3L5mN7pQ9rS1tU4vW6xY8zA2bC3dE5fG7hI9j")
```

## Read-Only Functions

### `get-gallery`
Retrieve gallery information.

**Parameters:**
- `gallery` (principal): Gallery address

**Returns:** `(ok (optional gallery-data))`

### `get-artist`
Retrieve artist information.

**Parameters:**
- `artist` (principal): Artist address

**Returns:** `(ok (optional artist-data))`

### `get-artwork`
Retrieve artwork details.

**Parameters:**
- `artwork-id` (uint): Artwork identifier

**Returns:** `(ok (optional artwork-data))`

### `get-artist-artworks`
Get all artworks by an artist.

**Parameters:**
- `artist` (principal): Artist address

**Returns:** `(ok (optional (list uint)))`

### `get-gallery-artworks`
Get all artworks authenticated by a gallery.

**Parameters:**
- `gallery` (principal): Gallery address

**Returns:** `(ok (optional (list uint)))`

### `get-gallery-count`
Get total number of registered galleries.

**Returns:** `(ok uint)`

### `get-artwork-count`
Get total number of authenticated artworks.

**Returns:** `(ok uint)`

### `get-artist-count`
Get total number of registered artists.

**Returns:** `(ok uint)`

### `check-gallery-validated`
Check if a gallery is validated.

**Parameters:**
- `gallery` (principal): Gallery address

**Returns:** `(ok bool)`

### `get-contract-owner`
Get the contract owner address.

**Returns:** `(ok principal)`

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action restricted to contract owner |
| u101 | `err-not-authorized` | Caller not authorized |
| u102 | `err-gallery-exists` | Gallery already registered |
| u103 | `err-gallery-not-found` | Gallery not found |
| u104 | `err-artist-not-found` | Artist not registered |
| u105 | `err-artwork-exists` | Artwork already exists |
| u106 | `err-artwork-not-found` | Artwork not found |
| u107 | `err-invalid-status` | Invalid status value |
| u108 | `err-already-validated` | Already validated |
| u109 | `err-not-gallery` | Caller is not a validated gallery |

## Deployment

### Prerequisites
- Clarinet CLI installed
- Stacks wallet configured
- STX for deployment fees

### Steps

1. Clone the repository:
```bash
git clone <repository-url>
cd artivault
```

2. Test the contract:
```bash
clarinet test
```

3. Deploy to testnet:
```bash
clarinet deploy --testnet
```

4. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Usage Workflow

### 1. Gallery Onboarding
```clarity
;; Step 1: Gallery registers
(contract-call? .artivault register-gallery "Contemporary Art Gallery" "ACC-2024-042")

;; Step 2: Owner validates the gallery
(contract-call? .artivault validate-gallery 'SP...)
```

### 2. Artist Registration
```clarity
;; Validated gallery registers an artist
(contract-call? .artivault register-artist
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  "Vincent Van Code"
  "ART-VVC-001")
```

### 3. Artwork Authentication
```clarity
;; Gallery authenticates an artwork
(contract-call? .artivault authenticate-artwork
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  "NFT"
  "The Blockchain Starry Night"
  "Digital Art"
  u1234567890
  "Mint"
  "QmYwAPJzv5CZsnA625s3Xf2nemtYgPpHdWEz79ojWnPbdG")
```

### 4. Verification
```clarity
;; Verify gallery status
(contract-call? .artivault check-gallery-validated 'SP...)

;; Get artwork details
(contract-call? .artivault get-artwork u1)

;; Get all artworks by artist
(contract-call? .artivault get-artist-artworks 'SP...)
```

## Limitations

- Maximum 100 artworks per artist tracked in the map
- Maximum 1000 artworks per gallery tracked in the map
- String lengths are fixed (see data structures)
- Only validated galleries can register artists and authenticate artworks
- Only contract owner can validate galleries

## Security Considerations

- **Centralized Validation**: Gallery validation is centralized to the contract owner
- **Immutable Records**: Once authenticated, artwork records cannot be modified
- **Access Control**: Multi-level authorization system prevents unauthorized actions
- **Data Integrity**: All data stored on-chain with IPFS references for content

## Future Enhancements

- [ ] Artwork transfer/provenance history
- [ ] Multi-signature validation for galleries
- [ ] Artwork condition updates
- [ ] Auction/marketplace integration
- [ ] Decentralized gallery validation through voting
- [ ] Artwork royalty tracking
- [ ] Collection management features

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Submit a pull request