import json
import urllib.request
import urllib.error

url = 'http://127.0.0.1:8000/api/auth/signup/'
data = json.dumps({
    'username': 'testuser123',
    'email': 'test@example.com',
    'password': 'pass12345'
}).encode('utf-8')
req = urllib.request.Request(url, data=data, headers={'Content-Type': 'application/json'})
try:
    with urllib.request.urlopen(req) as r:
        print('STATUS', r.status)
        print(r.read().decode())
except urllib.error.HTTPError as e:
    print('ERROR', e.code)
    print(e.read().decode())
except Exception as e:
    print('EXCEPTION', e)
