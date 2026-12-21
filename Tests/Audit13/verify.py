import json,re,zipfile
with zipfile.ZipFile("build/Community.zip") as z:
    prefix="IOViewExplorer-Community/"
    assert {i for i in z.namelist() if not i.endswith('/')}=={prefix+f for f in ('Audit.txt','pcidevices.json','pcidevices.txt','Report.html')}
    records=json.loads(z.read(prefix+'pcidevices.json'))
    for row in records:
        assert set(row)==set('PCIDebug VendorID DeviceID SubVendorID SubDeviceID ClassCode'.split())
        assert re.fullmatch('[0-9A-F]+:[0-9A-F]+[.][0-9A-F]+',row['PCIDebug'])
        assert all(type(v)==int for k,v in row.items() if k!='PCIDebug')
    for f in ['Audit.txt','Report.html']:
        content=z.read(prefix+f).decode()
        assert 'Datos excluidos' in content and 'UUID' in content and 'DSDT' in content
    usb=z.read(prefix+'Audit.txt').decode().splitlines()[7:]
    for row in usb:
        assert len(row.split('\t'))==6 and all(re.fullmatch('—|0x[A-F0-9]+|[0-9]+',v) for v in row.split('\t'))
    print('Privacy tests OK',len(records),len(usb))
