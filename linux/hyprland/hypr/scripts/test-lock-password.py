#!/usr/bin/env python3
"""Check your password against the exact PAM service hyprlock uses.

Run in a normal terminal:  python3 ~/.config/hypr/scripts/test-lock-password.py
  OK     -> PAM is fine; hyprlock was receiving different keystrokes.
  FAILED -> PAM itself rejects the password for the 'hyprlock' service.
"""
import ctypes
import ctypes.util
import getpass
import sys

SERVICE = sys.argv[1] if len(sys.argv) > 1 else "hyprlock"

libpam = ctypes.CDLL(ctypes.util.find_library("pam"))
libc = ctypes.CDLL(ctypes.util.find_library("c"))
libc.calloc.restype = ctypes.c_void_p
libc.calloc.argtypes = [ctypes.c_size_t, ctypes.c_size_t]
libc.strdup.restype = ctypes.c_void_p
libc.strdup.argtypes = [ctypes.c_char_p]


class PamMessage(ctypes.Structure):
    _fields_ = [("msg_style", ctypes.c_int), ("msg", ctypes.c_char_p)]


class PamResponse(ctypes.Structure):
    _fields_ = [("resp", ctypes.c_void_p), ("resp_retcode", ctypes.c_int)]


CONV_FUNC = ctypes.CFUNCTYPE(
    ctypes.c_int, ctypes.c_int,
    ctypes.POINTER(ctypes.POINTER(PamMessage)),
    ctypes.POINTER(ctypes.POINTER(PamResponse)),
    ctypes.c_void_p,
)


class PamConv(ctypes.Structure):
    _fields_ = [("conv", CONV_FUNC), ("appdata_ptr", ctypes.c_void_p)]


PROMPT_ECHO_OFF, PROMPT_ECHO_ON, ERROR_MSG, TEXT_INFO = 1, 2, 3, 4
password = getpass.getpass(f"Password (testing PAM service '{SERVICE}'): ").encode()


@CONV_FUNC
def conv(n, msgs, resp, _):
    arr = libc.calloc(n, ctypes.sizeof(PamResponse))
    resp[0] = ctypes.cast(arr, ctypes.POINTER(PamResponse))
    for i in range(n):
        m = msgs[i].contents
        text = (m.msg or b"").decode(errors="replace")
        print(f"  [PAM message style={m.msg_style}] {text}")
        if m.msg_style in (PROMPT_ECHO_OFF, PROMPT_ECHO_ON):
            resp.contents[i].resp = libc.strdup(password)
            resp.contents[i].resp_retcode = 0
    return 0


handle = ctypes.c_void_p()
libpam.pam_start.argtypes = [ctypes.c_char_p, ctypes.c_char_p,
                             ctypes.POINTER(PamConv), ctypes.POINTER(ctypes.c_void_p)]
libpam.pam_strerror.restype = ctypes.c_char_p
libpam.pam_strerror.argtypes = [ctypes.c_void_p, ctypes.c_int]

rc = libpam.pam_start(SERVICE.encode(), getpass.getuser().encode(),
                      ctypes.byref(PamConv(conv, None)), ctypes.byref(handle))
if rc == 0:
    rc = libpam.pam_authenticate(handle, 0)
print("RESULT:", "OK" if rc == 0 else f"FAILED ({libpam.pam_strerror(handle, rc).decode()})")
libpam.pam_end(handle, rc)
