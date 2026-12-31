"""Pokrene igru za provere na posebnom, nevidljivom desktopu: nista ne iskace na ekran i ne preotima tastaturu.
python -B tests/tiho.py SEKUNDI LOG program argumenti...   (kad istekne vreme, gasi samo ono sto je sam pokrenuo)"""
import ctypes
import msvcrt
import os
import subprocess
import sys
from ctypes import wintypes as w

k, u = ctypes.WinDLL("kernel32", use_last_error=True), ctypes.WinDLL("user32", use_last_error=True)


class SI(ctypes.Structure):
    _fields_ = [("cb", w.DWORD), ("r1", w.LPWSTR), ("lpDesktop", w.LPWSTR), ("lpTitle", w.LPWSTR)] + [(n, w.DWORD) for n in ("x", "y", "cx", "cy", "xc", "yc", "fill", "flags")] + [
        ("show", w.WORD), ("cb2", w.WORD), ("r2", ctypes.c_void_p), ("i", w.HANDLE), ("o", w.HANDLE), ("e", w.HANDLE)]


class PI(ctypes.Structure):
    _fields_ = [("p", w.HANDLE), ("t", w.HANDLE), ("pid", w.DWORD), ("tid", w.DWORD)]


u.CreateDesktopW.restype = w.HANDLE
u.CreateDesktopW.argtypes = [w.LPCWSTR, ctypes.c_void_p, ctypes.c_void_p, w.DWORD, w.DWORD, ctypes.c_void_p]
k.CreateJobObjectW.restype = w.HANDLE
k.CreateJobObjectW.argtypes = [ctypes.c_void_p, w.LPCWSTR]
k.AssignProcessToJobObject.argtypes = [w.HANDLE, w.HANDLE]
k.TerminateJobObject.argtypes = [w.HANDLE, w.UINT]
k.ResumeThread.argtypes = [w.HANDLE]
k.WaitForSingleObject.argtypes = [w.HANDLE, w.DWORD]
k.GetExitCodeProcess.argtypes = [w.HANDLE, ctypes.POINTER(w.DWORD)]
k.CreateProcessW.argtypes = [w.LPCWSTR, w.LPWSTR, ctypes.c_void_p, ctypes.c_void_p, w.BOOL, w.DWORD, ctypes.c_void_p, w.LPCWSTR, ctypes.POINTER(SI), ctypes.POINTER(PI)]

seconds, log, cmd = float(sys.argv[1]), sys.argv[2], sys.argv[3:]
desk = u.CreateDesktopW("igra_provere", None, None, 0, 0x10000000, None)
if not desk:
    sys.exit("nema desktopa: %d" % ctypes.get_last_error())
out = open(log, "wb")
h = msvcrt.get_osfhandle(out.fileno())
os.set_handle_inheritable(h, True)
si, pi = SI(), PI()
si.cb, si.lpDesktop, si.flags, si.o, si.e = ctypes.sizeof(SI), "igra_provere", 0x100, h, h
# 0x4 = krene tek kad udje u svoju grupu, 0x08000000 = bez konzole
if not k.CreateProcessW(None, subprocess.list2cmdline(cmd), None, None, True, 0x08000004, None, None, ctypes.byref(si), ctypes.byref(pi)):
    sys.exit("ne moze da krene: %d" % ctypes.get_last_error())
job = k.CreateJobObjectW(None, None)
k.AssignProcessToJobObject(job, pi.p)
k.ResumeThread(pi.t)
if k.WaitForSingleObject(pi.p, int(seconds * 1000)) != 0:
    k.TerminateJobObject(job, 124)
    k.WaitForSingleObject(pi.p, 5000)
code = w.DWORD()
k.GetExitCodeProcess(pi.p, ctypes.byref(code))
sys.exit(code.value)
