r"""
Feature for the :mod:`sage.libs.eclib.mwrank` module (requires eclib)
"""

from sage.config import eclib_enabled
from sage.features import PythonModule
from sage.features.build_feature import BuildFeature


class Libec(BuildFeature):
    r"""
    A :class:`sage.features.Feature` describing the presence of
    :mod:`sage.libs.eclib.mwrank`.

    This is a proxy for the availability of the libec library from the
    "eclib" package. The module :mod:`sage.libs.eclib.mwrank` is built
    if and only if the library is detected, usable, and enabled.

    The name "libec" was chosen in this case to distinguish the shared
    library from the other features that the eclib package provides,
    such as the "mwrank" executable.

    TESTS::

        sage: from sage.features.libec import Libec
        sage: Libec().is_present()  # needs libec
        FeatureTestResult('libec', True)
        sage: Libec().is_present()  # needs !libec
        FeatureTestResult('libec', False)

    """
    _enabled_in_build = eclib_enabled

    def __init__(self):
        r"""
        TESTS::

            sage: from sage.features.libec import Libec
            sage: isinstance(Libec(), Libec)
            True

        """
        super().__init__("libec", spkg="eclib", type="standard")


    def is_present_at_runtime(self):
        r"""
        TESTS::

            sage: from sage.features import FeatureTestResult
            sage: from sage.features.libec import Libec
            sage: lec = Libec()
            sage: result = lec.is_present_at_runtime()
            sage: isinstance(result, FeatureTestResult)
            True
            sage: result  # needs libec
            FeatureTestResult('libec', True)

        """
        result = PythonModule("sage.libs.eclib.mwrank")._is_present()
        result.feature = self
        return result

def all_features():
    return [Libec()]
