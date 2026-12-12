"""Unit test for private experimental ML-KEM-512 module."""
import pytest
from security.pqc_experimental import ml_kem_512_roundtrip, get_inventory

def test_ml_kem_512_roundtrip():
    assert ml_kem_512_roundtrip() is True

def test_inventory_status():
    inv = get_inventory()
    assert inv["ml_kem_512"]["status"] == "internally_tested_in_this_module"
    assert inv["ml_dsa"]["status"] == "not_implemented"
    assert inv["hybrid_handshake"]["status"] == "not_implemented"
