"""
Private experimental cryptographic inventory and ML-KEM-512 integration.
Evidence tier: SPECIFICATION + Internally tested (this module only).
Not for public reliance. Human-gated.
"""
from __future__ import annotations
import pqcrypto.kem.ml_kem_512 as ml_kem_512

INVENTORY = {
    "ml_kem_512": {
        "standard": "FIPS 203 (ML-KEM)",
        "status": "internally_tested_in_this_module",
        "library": "pqcrypto",
        "note": "Experimental only. Not integrated into TrustOS authorization or ledger paths."
    },
    "ml_dsa": {"status": "not_implemented"},
    "slh_dsa": {"status": "not_implemented"},
    "hybrid_handshake": {"status": "not_implemented"},
}

def ml_kem_512_roundtrip() -> bool:
    """Perform one ML-KEM-512 keygen / encaps / decaps cycle. Returns True on success."""
    public_key, secret_key = ml_kem_512.keygen()
    ciphertext, shared_secret = ml_kem_512.encaps(public_key)
    recovered = ml_kem_512.decaps(secret_key, ciphertext)
    return shared_secret == recovered

def get_inventory() -> dict:
    return INVENTORY.copy()
