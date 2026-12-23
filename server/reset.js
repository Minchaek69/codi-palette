// db.json을 처음 상태(db.seed.json)로 되돌린다.
// 씨앗 일정의 날짜는 오늘을 기준으로 옮긴다 → 언제 켜도 '오늘 일정'이 보인다.
const fs = require('fs');
const path = require('path');

const file = (name) => path.join(__dirname, name);
const db = JSON.parse(fs.readFileSync(file('db.seed.json'), 'utf8'));
const utc = (s) => Date.UTC(...s.split('-').map((n, i) => (i === 1 ? n - 1 : +n)));

const now = new Date();
const today = Date.UTC(now.getFullYear(), now.getMonth(), now.getDate());
const shift = today - Math.min(...db.plans.map((p) => utc(p.date)));
for (const p of db.plans) {
  p.date = new Date(utc(p.date) + shift).toISOString().slice(0, 10);
}
// 일기는 날짜가 곧 id다
for (const d of db.diary || []) {
  d.date = d.id = new Date(utc(d.date) + shift).toISOString().slice(0, 10);
}
fs.writeFileSync(file('db.json'), JSON.stringify(db, null, 2) + '\n');
console.log('db.json을 처음 상태로 되돌렸습니다. 첫 일정 날짜:', db.plans[0].date);
