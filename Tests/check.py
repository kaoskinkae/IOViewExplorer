import json,re,zipfile,sys
with zipfile.ZipFile(sys.argv[1]) as z:
    prefix='IOViewExplorer-PCI/pcidevices.'
    assert sorted(n for n in z.namelist() if not n.endswith('/'))==[prefix+'json',prefix+'txt']
    rows=json.loads(z.read(prefix+'json'))
    lines=z.read(prefix+'txt').decode().splitlines()
    keys='PCIDebug VendorID DeviceID SubVendorID SubDeviceID ClassCode'.split()
    assert lines[0].split()=='DEBUG VID DID SVID SDID ClassCode'.split() and len(lines)==len(rows)+1
    for r,line in zip(rows,lines[1:]):
        assert set(r)==set(keys) and re.fullmatch('[0-9A-F]+:[0-9A-F]+[.][0-9A-F]+',r['PCIDebug'])
        assert all(type(r[k]) is int for k in keys[1:])
        assert re.fullmatch('[A-F0-9.:\t]+',line)
    print(len(rows),'PCI OK')
