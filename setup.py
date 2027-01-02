#!/usr/bin/python3

import os
import platform

from setuptools import Extension, setup

is_windows = platform.system() == "Windows"
use_limited_api = "USE_LIMITED_API" in os.environ

define_macros = []
options = {}
if use_limited_api:
    define_macros.append(("Py_LIMITED_API", 0x030B0000))  # 3.11
    options["bdist_wheel"] = {"py_limited_api": "cp311"}

ext_modules = [
    Extension(
        "cwcwidth._impl",
        ["cwcwidth/_icu.pyx" if is_windows else "cwcwidth/_impl.pyx"],
        libraries=["icu"] if is_windows else [],
        define_macros=define_macros,
        py_limited_api=use_limited_api,
    )
]

setup(
    ext_modules=ext_modules,
    packages=["cwcwidth"],
    package_data={
        "cwcwidth": ["_impl.pyi", "py.typed"],
    },
    options=options,
)
