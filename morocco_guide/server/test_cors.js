const http = require('http');

const opts = {
  hostname: 'localhost',
  port: 8080,
  path: '/cities',
  method: 'GET',
  headers: {
    'Origin': 'http://localhost:5173',
    'Content-Type': 'application/json'
  }
};

http.request(opts, (res) => {
  console.log('Status:', res.statusCode);
  console.log('CORS Headers:');
  console.log('  Access-Control-Allow-Origin:', res.headers['access-control-allow-origin']);
  console.log('  Access-Control-Allow-Credentials:', res.headers['access-control-allow-credentials']);
  let data = '';
  res.on('data', d => data += d);
  res.on('end', () => {
    const parsed = JSON.parse(data);
    console.log('Response cities count:', parsed.cities?.length);
    process.exit(0);
  });
}).end();
