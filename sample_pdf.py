from pathlib import Path

text = '''Company Name: Acme Bank Secure
Industry: Finance
Employees: 870
Annual Revenue: 320
Compliance Score: 82
Recent Incidents: 1
Security Budget: 2.5
Headquarters: North America
'''

lines = text.splitlines()
content_lines = []
for i, line in enumerate(lines):
    # Use literal PDF text operations
    content_lines.append(f'BT /F1 12 Tf 50 {740-20*i} Td ({line}) Tj ET')

content = '\n'.join(content_lines).encode('latin1')

objects = []
objects.append(b'%PDF-1.4\n')
objects.append(b'1 0 obj<< /Type /Catalog /Pages 2 0 R >>\nendobj\n')
objects.append(b'2 0 obj<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n')
objects.append(b'3 0 obj<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>\nendobj\n')
objects.append(f'4 0 obj<< /Length {len(content)} >>\nstream\n'.encode('latin1'))
objects.append(content + b'\nendstream\nendobj\n')
objects.append(b'5 0 obj<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n')

# calculate xref offsets
byte_stream = b''.join(objects)

xref_start = len(byte_stream)

xref_lines = [b'xref\n0 6\n0000000000 65535 f \n']
offset = len(objects[0])
for obj in objects[1:]:
    xref_lines.append(f'{offset:010d} 00000 n \n'.encode('latin1'))
    offset += len(obj)

trailer = b'trailer<< /Size 6 /Root 1 0 R >>\nstartxref\n' + str(xref_start).encode('latin1') + b'\n%%EOF\n'

Path('sample_company_data.pdf').write_bytes(byte_stream + b''.join(xref_lines) + trailer)
print('Created sample_company_data.pdf')
