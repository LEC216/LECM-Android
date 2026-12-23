"""Copy only APK payload entries. Drop temporary v1 signatures and the v2/v3 signing block."""
import re
import sys
from zipfile import ZipFile

with ZipFile(sys.argv[1]) as source, ZipFile(sys.argv[2], "x") as target:
    if len(source.namelist()) != len(set(source.namelist())):
        raise SystemExit("Duplicate APK entries")
    for entry in source.infolist():
        if re.fullmatch(r"META-INF/(?:MANIFEST\.MF|[^/]+\.(?:SF|RSA|DSA|EC)|SIG-[^/]+)",
                        entry.filename, re.I):
            continue
        if re.search(r"\.(?:keystore|p12|pfx|jks|pem|key|jar|mcworld|mca)$", entry.filename, re.I):
            raise SystemExit("Forbidden payload entry")
        data = source.read(entry)
        entry.extra = b""  # Recompute alignment before signing.
        target.writestr(entry, data)
