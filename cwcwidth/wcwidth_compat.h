/**
 * Copyright 2021-2025 Sebastian Ramacher <sebastian@ramacher.at>
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

#ifndef WCWIDTH_COMPAT_H
#define WCWIDTH_COMPAT_H

#include <pyconfig.h>

#if !defined(_WIN32) && !defined(_XOPEN_SOURCE)
#define _XOPEN_SOURCE
#endif

#include <stdint.h>
#include <wchar.h>

#if defined(USE_MK_WCWIDTH)
/* Provide declarations for Markus Kuhn's implementation. */
#define CWCWIDTH_USE_FALLBACK 1
int mk_wcwidth(uint32_t ucs);
int mk_wcswidth(const wchar_t *pwcs, size_t n);

#define wcwidth mk_wcwidth
#define wcswidth mk_wcswidth
#else
#define CWCWIDTH_USE_FALLBACK 0
#endif

#endif
