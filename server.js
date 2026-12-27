const express = require('express');
const { execFile } = require('child_process');
const path = require('path');
const fs = require('fs');
const crypto = require('crypto');
const os = require('os');

const app = express();
const SWIFT_PATH = 'C:\\Program Files (x86)\\Cepstral\\bin\\swift.exe'; // Cepstral 설치 경로에 맞게 수정

// 외부 웹/앱(Wrapper Offline 등)에서 호출할 수 있도록 CORS 허용
app.use((req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  next();
});

app.get('/tts', (req, res) => {
  const voice = req.query.voice || 'Allison';
  const text = req.query.text;
  const isDownload = req.query.download !== 'false';

  if (!text) return res.status(400).send('Missing text parameter');

  const id = crypto.randomUUID();
  const tempTxt = path.join(os.tmpdir(), `tts_${id}.txt`);
  const tempWav = path.join(os.tmpdir(), `tts_${id}.wav`);

  fs.writeFileSync(tempTxt, text, 'utf8');

  execFile(SWIFT_PATH, ['-n', voice, '-f', tempTxt, '-o', tempWav], (err) => {
    fs.unlink(tempTxt, () => {});

    if (err || !fs.existsSync(tempWav)) {
      return res.status(500).send('TTS synthesis failed');
    }

    const stat = fs.statSync(tempWav);
    const filename = `${voice}_${Date.now()}.wav`;

    res.setHeader('Content-Type', 'audio/wav');
    res.setHeader('Content-Length', stat.size);


    if (isDownload) {
      res.setHeader('Content-Disposition', `attachment; filename="${filename}"`);
    } else {
      res.setHeader('Content-Disposition', `inline; filename="${filename}"`);
    }

    const stream = fs.createReadStream(tempWav);
    stream.pipe(res);
    stream.on('close', () => fs.unlink(tempWav, () => {}));
  });
});

app.listen(3000, () => {
  console.log('Cepstral 5 TTS Download Server running at http://localhost:3000');
});
