from pathlib import Path

path = Path('app.py')
text = path.read_bytes()
idx = text.find(b'Muscul')
print('idx', idx)
print(text[idx:idx+40])
print(text[idx:idx+40].decode('utf-8', errors='backslashreplace'))
