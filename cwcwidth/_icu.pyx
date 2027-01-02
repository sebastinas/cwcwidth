# Copyright 2027 Sebastian Ramacher <sebastian@ramacher.at>
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

# cython: language_level=3, warn.unused=True

from libc.stddef cimport size_t

cdef extern from "icu.h" nogil:
    enum:
        U_UNASSIGNED
        U_SURROGATE
        UCHAR_DEFAULT_IGNORABLE_CODE_POINT
        U_CONTROL_CHAR
        U_NON_SPACING_MARK
        U_ENCLOSING_MARK
        U_FORMAT_CHAR
        U_LINE_SEPARATOR
        U_PARAGRAPH_SEPARATOR
        UCHAR_EAST_ASIAN_WIDTH
        U_EA_WIDE
        U_EA_FULLWIDTH

    int u_charType(Py_UCS4 c)
    int u_getIntPropertyValue(Py_UCS4 c, int prop)


cdef int codepoint_width(Py_UCS4 c) noexcept nogil:
    if c == 0:
        return 0
    if 0x20 <= c < 0x7f:  # Printable ASCII
        return 1
    cdef int category = u_charType(c)
    if category in (U_CONTROL_CHAR, U_LINE_SEPARATOR, U_PARAGRAPH_SEPARATOR,
                    U_UNASSIGNED, U_SURROGATE):
        return -1
    if category in (U_NON_SPACING_MARK, U_ENCLOSING_MARK):
        return 0
    if category == U_FORMAT_CHAR:
        # glibc gives soft hyphen and non-ignorable format characters one cell.
        if c == 0xad:
            return 1
        return 0 if u_getIntPropertyValue(c, UCHAR_DEFAULT_IGNORABLE_CODE_POINT) else 1

    # Hangul medial vowels, trailing consonants and compatibility fillers.
    if 0x1160 <= c <= 0x11ff or 0xd7b0 <= c <= 0xd7fb or c in (0x3164, 0xffa0):
        return 0
    # glibc treats circled numbers on black squares as wide.
    if 0x3248 <= c <= 0x324f:
        return 2

    cdef int width = u_getIntPropertyValue(c, UCHAR_EAST_ASIAN_WIDTH)
    return 2 if width in (U_EA_WIDE, U_EA_FULLWIDTH) else 1


def wcswidth(str pwcs not None, n=None):
    """Return the terminal width of up to n code points, counting embedded NULs as zero."""
    cdef Py_ssize_t length = len(pwcs)
    cdef size_t limit
    if n is not None:
        limit = <size_t>n
        if limit < <size_t>length:
            length = <Py_ssize_t>limit

    cdef Py_ssize_t i, total = 0
    cdef int width
    for i in range(length):
        width = codepoint_width(ord(pwcs[i]))
        if width < 0:
            return -1
        total += width
    return total


def wcwidth(str wc not None):
    """Return the terminal width of one Unicode character."""
    if len(wc) != 1:
        raise ValueError("Expected one unicode character")
    return codepoint_width(ord(wc))
