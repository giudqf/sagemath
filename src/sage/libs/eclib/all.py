from sage.libs.eclib.constructor import CremonaModularSymbols
from sage.libs.eclib.interface import mwrank_EllipticCurve, mwrank_MordellWeil

from sage.misc.lazy_import import lazy_import
from sage.features.libec import Libec
lazy_import(
    "sage.libs.eclib.mwrank",
    ["get_precision", "set_precision", "initprimes"],
    ["get_precision", "set_precision", "mwrank_initprimes"],
    feature=Libec()
)
