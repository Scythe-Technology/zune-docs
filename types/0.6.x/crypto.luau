--- @name Cryptography
--- @global `zune.crypto`
--- @summary Hashing, HMAC, password hashing, AEAD encryption, TLS, key exchange, digital signatures, UUIDs, and secure random generation.

type __0__ = typeof(nil);

type Input = string | buffer;

--- @class
--- @summary An incremental hash or HMAC state created by `crypto.createHash`.
---
--- ```luau
--- local hash = zune.crypto.createHash("sha256")
--- hash:update("hello ")
--- hash:update("world")
--- print(hash:digest("hex"))
--- ```
type CryptoHash = {
    --- Finalize the hash.
    --- Unkeyed hashers reset automatically so they can be reused. Keyed (HMAC) hashers cannot be reused after finalizing.
    --- @default_param encoding "binary"
    --- @return [digest] Hash digest as a buffer (`"binary"`) or encoded string (`"hex"` or `"base64"`).
    digest:
        & ((self: CryptoHash) -> buffer)
        & ((self: CryptoHash, encoding: "binary") -> buffer)
        & ((self: CryptoHash, encoding: "hex" | "base64") -> string)
        & ((self: CryptoHash, encoding: string) -> string | buffer),
    --- Add bytes into the hash state.
    --- @throws [Crypto Error] Throws `hasher already used` if called on a keyed hasher after `digest`.
    update: (self: CryptoHash, value: string | buffer) -> (),
    --- Clone the current hash state into a separate copy.
    --- @throws [Crypto Error] Throws `hasher already used` if called on a keyed hasher after `digest`.
    copy: (self: CryptoHash) -> CryptoHash,
}

--- @class
--- @summary A TLS client or server session that works directly on raw buffers (not tied to a socket).
---
--- ```luau
--- local tls = zune.crypto.tls.createClient({
---     host = "example.com",
---     ca = zune.crypto.tls.bundleFromSystem(),
--- })
--- local out = buffer.create(zune.crypto.tls.MAX_RECORD_SIZE)
--- local done, read, written = tls:handshake("", nil, nil, out)
--- ```
type CryptoTls = {
    --- Whether the TLS handshake has completed.
    established: boolean,

    --- Advance the TLS handshake with received bytes and write outgoing handshake records into `send`.
    --- @return [done] `true` once the handshake has completed.
    --- @return [bytes read] Number of bytes read from `recv`.
    --- @return [bytes written] Number of outgoing handshake bytes written to `send`.
    --- @throws [Tls Error] Throws `already established` or `dead state` if the connection is not currently handshaking.
    handshake: (self: CryptoTls, recv: string | buffer, recvOffset: number?, recvCount: number?, send: buffer, sendOffset: number?, sendCount: number?) -> (boolean, number, number),
    --- Encrypt `cleartext` into TLS records in `ciphertext`.
    --- @return [bytes read] Number of plaintext bytes read from `cleartext`.
    --- @return [bytes written] Number of encrypted bytes written to `ciphertext`.
    --- @throws [Tls Error] Throws `not established` if the handshake has not completed.
    encrypt: (self: CryptoTls, cleartext: string | buffer, cleartextOffset: number?, cleartextCount: number?, ciphertext: buffer, ciphertextOffset: number?, ciphertextCount: number?) -> (number, number),
    --- Decrypt TLS records from `ciphertext` into `cleartext`.
    --- @return [bytes read] Number of ciphertext bytes read from `ciphertext`.
    --- @return [bytes written] Number of plaintext bytes written to `cleartext`.
    --- @return [peer closed] `true` if the peer sent a `close_notify` alert.
    --- @throws [Tls Error] Throws `not established` if the handshake has not completed.
    decrypt: (self: CryptoTls, ciphertext: string | buffer, ciphertextOffset: number?, ciphertextCount: number?, cleartext: buffer, cleartextOffset: number?, cleartextCount: number?) -> (number, number, boolean),
    --- Get the negotiated ALPN protocol name.
    --- @return [protocol] Negotiated ALPN protocol name, or `nil` if none was negotiated.
    alpn: (self: CryptoTls) -> string?,
    --- Write a TLS `close_notify` alert record into `ciphertext`.
    --- @return [bytes written] Number of bytes written to `ciphertext`.
    --- @throws [Tls Error] Throws `not established` if the handshake has not completed.
    close: (self: CryptoTls, ciphertext: buffer, ciphertextOffset: number?, ciphertextCount: number?) -> number,
}

--- @class
--- @summary A collection of trusted CA certificates used to verify TLS peers.
---
--- ```luau
--- local ca = zune.crypto.tls.bundleFromSystem()
--- local tls = zune.crypto.tls.createClient({
---     host = "example.com",
---     ca = ca,
--- })
--- ```
type TlsCertBundle = {}

--- @class
--- @summary A certificate chain and matching private key used to authenticate a TLS server.
---
--- ```luau
--- local auth = zune.crypto.tls.keyPairFromFile("cert.pem", "key.pem")
--- local server = zune.crypto.tls.createServer({ auth = auth })
--- ```
type TlsCertKeyPair = {}

export type CryptoHashAlgorithms =
    | "sha1"
    | "md5"
    | "blake3"
    | "sha224"
    | "sha256"
    | "sha384"
    | "sha512"
    | "sha3_224"
    | "sha3_256"
    | "sha3_384"
    | "sha3_512"
    | "sha3_shake128"
    | "sha3_shake256"
    | "blake2b128"
    | "blake2b160"
    | "blake2b256"
    | "blake2b384"
    | "blake2b512"
    | "blake2s128"
    | "blake2s160"
    | "blake2s224"
    | "blake2s256"

export type CryptoPasswordOptions = {
    --- Password hashing algorithm to use.
    --- @default "argon2id"
    algorithm: ("bcrypt" | "argon2d" | "argon2i" | "argon2id")?,
    --- Work factor for `bcrypt` (`4` to `31`).
    --- @default 4
    cost: number?,
    --- Number of iterations for `argon2`.
    --- @default 2
    time_cost: number?,
    --- Memory usage for `argon2`, in KiB.
    --- @default 65536
    memory_cost: number?,
    --- Number of threads for `argon2`.
    --- @default 1
    threads: number?,
}

export type CryptoKeyPair = {
    public_key: buffer,
    secret_key: buffer,
}

export type CryptoKemEncapsulated = {
    shared_secret: buffer,
    ciphertext: buffer,
}

type EncryptedData = {
    cipher: buffer,
    tag: buffer,
}

type Aead = {
    --- Encrypt `data` and return its ciphertext and auth tag.
    --- Required key and nonce lengths depend on the algorithm.
    --- @param ad Optional associated data to authenticate without encrypting.
    encrypt: (data: Input, key: Input, nonce: Input, ad: Input?) -> EncryptedData,
    --- Verify `tag` and decrypt `cipher`.
    --- Required key, nonce, and tag lengths depend on the algorithm.
    --- @param ad Optional associated data matching what was passed to `encrypt`.
    --- @return [plaintext] Decrypted plaintext string.
    --- @throws [Crypto Error] Throws if authentication fails or input lengths are invalid.
    decrypt: (cipher: Input, tag: Input, key: Input, nonce: Input, ad: Input?) -> string,
}

export type CreateTlsClientOptions = {
    host: string,
    --- Trusted CA certificate bundle. Required unless `insecure_skip_verify` is `true`.
    ca: TlsCertBundle?,
    --- Disable server certificate verification when `true`.
    --- @default false
    insecure_skip_verify: boolean?,
    --- Ordered list of ALPN protocol names to advertise (each 1 to 255 bytes).
    alpn: {string}?,
}

export type CreateTlsServerOptions = {
    auth: TlsCertKeyPair,
    --- Ordered list of ALPN protocol names supported by the server (each 1 to 255 bytes).
    alpn: {string}?,
}

export type KemAlgorithm = {
    --- Generate a key pair for this KEM algorithm.
    --- @param seed Optional seed for repeatable results.
    generateKeyPair: (seed: Input?) -> CryptoKeyPair,
    --- Create and wrap a fresh shared secret for `publicKey`.
    --- @param seed Optional seed for repeatable results.
    encapsulate: (publicKey: Input, seed: Input?) -> CryptoKemEncapsulated,
    --- Unwrap `ciphertext` with `secretKey` to recover the shared secret.
    decapsulate: (ciphertext: Input, secretKey: Input) -> buffer,
}

export type MldsaAlgorithm = {
    --- Generate a key pair for this ML-DSA signature algorithm.
    --- @param seed Optional seed for repeatable results.
    generateKeyPair: (seed: Input?) -> CryptoKeyPair,
    --- Sign `message` with `secretKey`.
    --- @param context Optional context bytes bound into the signature.
    sign: (message: Input, secretKey: Input, context: Input?) -> buffer,
    --- Verify that `signature` is valid for `message` and `publicKey`.
    --- @param context Optional context bytes matching what was passed to `sign`.
    verify: (signature: Input, message: Input, publicKey: Input, context: Input?) -> boolean,
}

type CryptoLib = {
    --- Create an incremental hasher for `algorithm`.
    --- @param secret Optional secret key to create an HMAC instead of an unkeyed hash.
    createHash: (algorithm: CryptoHashAlgorithms, secret: string | buffer?) -> CryptoHash,
    --- Compare `a` and `b` in constant time to prevent timing attacks.
    --- @return [equal] `true` if identical, or `false` immediately if their lengths differ.
    timingSafeEql: (a: Input, b: Input) -> boolean,
    password: {
        --- Hash `password` into a PHC-encoded string suitable for `verify`.
        --- @throws Crypto Error
        hash: (password: string | buffer, opts: CryptoPasswordOptions?) -> string,
        --- Verify `password` against a stored PHC-encoded `hash`.
        --- @return [valid] `true` if the password matches, or `false` on mismatch.
        --- @throws [Crypto Error] Throws if `hash` is not a valid PHC-encoded string (or shorter than 8 bytes).
        verify: (password: string | buffer, hash: string | buffer) -> boolean,
    },
    uuid: {
        --- Generate a random RFC 4122 version 4 UUID string.
        v4: () -> string,
        --- Generate a time-ordered RFC 9562 version 7 UUID string.
        v7: () -> string,
    },
    --- Cryptographically secure random number generation.
    random: {
        --- Generate a cryptographically secure float in `[0, 1)`, or in `[min, max)` when `min` and `max` are given.
        --- @throws [Crypto Error] Throws if `min` is greater than `max`.
        nextNumber:
            & (() -> number)
            & ((min: number, max: number) -> number),
        --- Generate a cryptographically secure integer across the full `i32` range, or in the inclusive range `[min, max]`.
        --- @throws [Crypto Error] Throws if `min` is greater than `max`.
        nextInteger:
            & (() -> number)
            & ((min: number, max: number) -> number),
        --- Generate a cryptographically secure random boolean.
        boolean: () -> boolean,
        --- Fill `length` bytes of `buffer` starting at `offset` with cryptographically secure random bytes.
        --- @throws [Memory Error] Throws if `offset + length` exceeds the buffer size.
        fill: (buffer: buffer, offset: number, length: number) -> (),
    },
    aead: {
        aes_gcm: {
            Aes128Gcm: Aead,
            Aes256Gcm: Aead,
        },
        aes_gcm_siv: {
            Aes128GcmSiv: Aead,
            Aes256GcmSiv: Aead,
        },
        aes_ccm: {
            Aes128Ccm0: Aead,
            Aes128Ccm8: Aead,
            Aes128Ccm16: Aead,
            Aes256Ccm0: Aead,
            Aes256Ccm8: Aead,
            Aes256Ccm16: Aead,
        },
        aes_ocb: {
            Aes128Ocb: Aead,
            Aes256Ocb: Aead,
        },
        aes_siv: {
            Aes128Siv: Aead,
            Aes256Siv: Aead,
        },
        aegis: {
            Aegis128X4: Aead,
            Aegis128X2: Aead,
            Aegis128L: Aead,
            Aegis256X4: Aead,
            Aegis256X2: Aead,
            Aegis256: Aead,
            Aegis128X4_256: Aead,
            Aegis128X2_256: Aead,
            Aegis128L_256: Aead,
            Aegis256X4_256: Aead,
            Aegis256X2_256: Aead,
            Aegis256_256: Aead,
        },
        ascon: {
            AsconAead128: Aead,
        },
        chacha_poly: {
            ChaCha8Poly1305: Aead,
            ChaCha12Poly1305: Aead,
            ChaCha20Poly1305: Aead,
            XChaCha8Poly1305: Aead,
            XChaCha12Poly1305: Aead,
            XChaCha20Poly1305: Aead,
        },
        salsa_poly: {
            XSalsa20Poly1305: Aead,
        },
        isap: {
            IsapA128A: Aead,
        },
    },
    tls: {
        --- Maximum size of a single TLS record produced by zune, in bytes.
        MAX_RECORD_SIZE: number,

        --- Load the system's root CA certificate bundle.
        --- @throws IO Error
        --- @throws Tls Error
        bundleFromSystem: () -> TlsCertBundle,
        --- Load a CA certificate bundle from a PEM file at `file`.
        --- @throws [IO Error] Throws `FileNotFound` if the file does not exist.
        --- @throws Tls Error
        bundleFromFile: (file: string) -> TlsCertBundle,
        --- Parse a CA certificate bundle from PEM-encoded bytes in memory.
        --- @throws Tls Error
        bundleFromMemory: (pem: string | buffer) -> TlsCertBundle,
        --- Load a server certificate and private key from two PEM files.
        --- @throws IO Error
        --- @throws Tls Error
        keyPairFromFile: (certFile: string, keyFile: string) -> TlsCertKeyPair,
        --- Parse a server certificate and private key from PEM-encoded bytes in memory.
        --- @throws Tls Error
        keyPairFromMemory: (certPem: string | buffer, keyPem: string | buffer) -> TlsCertKeyPair,
        --- Create a TLS client session.
        createClient: (opts: CreateTlsClientOptions) -> CryptoTls,
        --- Create a TLS server session.
        createServer: (opts: CreateTlsServerOptions) -> CryptoTls,
    },
    ed25519: {
        --- Generate an Ed25519 key pair (32-byte public key, 64-byte secret key).
        --- @param seed Optional 32-byte seed to get the same key pair every time.
        generateKeyPair: (seed: Input?) -> CryptoKeyPair,
        --- Sign `message` with an Ed25519 secret key.
        --- @param secretKey 32-byte or 64-byte Ed25519 secret key.
        --- @return [signature] 64-byte signature buffer.
        sign: (message: Input, secretKey: Input) -> buffer,
        --- Verify that `signature` is valid for `message` and `publicKey`.
        --- @return [valid] `true` if valid, or `false` on an invalid signature or length.
        verify: (signature: Input, message: Input, publicKey: Input) -> boolean,
    },
    x25519: {
        --- Generate an X25519 key pair (32-byte keys).
        --- @param seed Optional 32-byte seed to get the same key pair every time.
        generateKeyPair: (seed: Input?) -> CryptoKeyPair,
        --- Derive the 32-byte X25519 public key from `secretKey`.
        --- @param secretKey 32-byte X25519 secret key.
        recoverPublicKey: (secretKey: Input) -> buffer,
        --- Derive the 32-byte X25519 shared secret.
        --- @param secretKey 32-byte local secret key.
        --- @param publicKey 32-byte peer public key.
        scalarmult: (secretKey: Input, publicKey: Input) -> buffer,
    },
    hkdf: {
        --- Run the HKDF-Extract step, mixing `salt` and `ikm` into a key (PRK).
        --- @param ikm Input key bytes.
        extract: (algorithm: "sha256" | "sha512", salt: Input, ikm: Input) -> buffer,
        --- Run the HKDF-Expand step, deriving `length` bytes of key material from `prk` and `info`.
        --- @param prk Pseudorandom key (32 bytes for `"sha256"`, 64 bytes for `"sha512"`).
        --- @param info Optional context bytes.
        --- @param length Output length in bytes (max `8160` for `"sha256"`, `16320` for `"sha512"`).
        --- @throws [Crypto Error] Throws if `length` exceeds the maximum for `algorithm`.
        expand: (algorithm: "sha256" | "sha512", prk: Input, info: Input, length: number) -> buffer,
    },
    kem: {
        MlKem512: KemAlgorithm,
        MlKem768: KemAlgorithm,
        MlKem1024: KemAlgorithm,
        MlKem768X25519: KemAlgorithm,
        MlKem768P256: KemAlgorithm,
        MlKem1024P384: KemAlgorithm,
    },
    mldsa: {
        MlDsa44: MldsaAlgorithm,
        MlDsa65: MldsaAlgorithm,
        MlDsa87: MldsaAlgorithm,
    },
}

return {} :: CryptoLib;
