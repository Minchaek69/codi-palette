// 세탁법 — 옷 이름의 낱말 · 종류 · 두께 · 색으로 어떤 천인지 짐작해 빨래 방법을 알려 준다.
// 천을 직접 아는 것이 아니므로 화면은 늘 '옷 안쪽 라벨이 먼저'라고 함께 말한다.
//
// 확인한 자료 (문장은 옮기지 않고 사실만 확인해 새로 썼다)
// - 기호의 모양 · 뜻: GINETEX, Textile care symbols
//   https://www.ginetex.net/userfiles/files/Textile_care_symbols_en.pdf
// - 한국 표시(중성세제 · 짜는 방법 · 가죽은 전문점): 국가기술표준원 공고 제2016-259호 표 12, KS K 0021 인용
//   https://members.wto.org/crnattachments/2016/TBT/KOR/16_4260_00_x.pdf
// - 울 · 니트(미지근한 물, 울 전용 세제, 뉘어서 그늘에): Woolmark
//   https://www.woolmark.com/ko/care/how-to-wash-wool-sweater/
//   https://www.woolmark.com/care/washing-instruction-symbols-explained/
// - 울 코트(솔질, 한 철에 한두 번, 숨 쉬는 커버): Rudsak, Alpha60, Untouched World
//   https://rudsak.com/blogs/rudsak/wool-coat-care-guide
//   https://www.alpha60.com.au/pages/wool-outerwear-care-guide
//   https://www.untouchedworld.com/blogs/journal/less-washing-more-wearing-a-care-guide-for-wool-coats
// - 패딩: Arc'teryx, 뉴시스(2017-12-06)
//   https://arcteryx.com/ca/en/help/product-care/wash-dry-down
//   https://mobile.newsis.com/view/NISX20171206_0000168359
// - 데님(뒤집어 찬물, 진한 색은 따로, 열 번쯤 입고): Levi's
//   https://help.levi.com/hc/en-us/articles/15463553339917-How-to-Wash-and-Care-for-Your-Levi-s-Denim
//   https://www.levi.com/US/en_US/blog/article/the-definitive-guide-to-denim
// - 기능성 옷 · 바람막이(유연제 · 표백제 · 드라이클리닝 피하기): LG전자
//   https://www.lge.co.kr/story/life/thinq-discover-clothing-013
// - 플리스: Patagonia https://www.patagonia.com/product-care.html
//   Cotopaxi https://www.cotopaxi.com/blogs/impact/how-to-care-for-fleece
// - 가죽 · 스웨이드 · 양털: Lakeland Leather https://www.lakelandleather.co.uk/pages/caring-for-your-leather
//   Frye https://www.thefryecompany.com/pages/leather-care
// - 린넨 · 실크: AEG https://aeg.co.uk/discover/blog/laundry/preserving-the-elegance-how-to-wash-silk-linens-without-damage
//   Parachute https://parachutehome.com/blog/how-to-wash-silk
// - 운동화: Nike https://www.nike.com/a/how-to-clean-shoes · https://www.nike.com/a/can-you-put-shoes-in-the-washer
// - 모자: New Era https://www.neweracap.com/blogs/stories/how-to-clean-and-care-for-your-cap
// - 천 가방: https://maptote.com/blog/how-to-wash-a-cotton-canvas-tote-bag
// - 빨래 주기(스웨터 서너 번, 두꺼운 코트 1년에 한두 번): Utah State University Extension
//   https://extension.usu.edu/news_sections/home_family_and_food/the-dirt-on-laundry-how-often-to-wash
// - 얼룩: Mississippi State Univ. Extension P1400 (커피 · 볼펜)
//   https://extension.msstate.edu/sites/default/files/publications/publications/p1400.pdf
//   Texas A&M AgriLife Quick Stain Removal Guide (화장품 = 기름 얼룩, 건조기 금지)
//   https://agrilifeextension.tamu.edu/wp-content/uploads/2025/04/Quick-Stain-Removal-Guide.pdf
//   New Mexico State Univ. C-502 (땀, 락스와 암모니아) https://pubs.nmsu.edu/_c/C502/
//   LG전자 (김치 국물) https://www.lge.co.kr/story/life/thinq-discover-clothing-064
// - 락스를 산과 섞지 않기: Transport Canada CANUTEC
//   https://tc.canada.ca/en/dangerous-goods/canutec/articles/improper-mixing-common-household-cleaning-products
import '../models/item.dart';

/// 라벨 기호. [label]은 그림 밑의 짧은 말, [meaning]은 눌렀을 때의 풀이
enum CareSign {
  wash40('세탁기 40℃', '40℃ 이하의 물로 세탁기에 빨아요.'),
  wash30('세탁기 30℃', '30℃ 이하의 물로 세탁기에 빨아요.'),
  wash30Mild('약하게 30℃', '밑줄 하나는 약한 코스. 빨래를 조금만 넣고 짧게 탈수해요.'),
  wash30Wool('울코스 30℃', '밑줄 둘은 가장 약한 코스. 세탁기의 울 코스예요.'),
  hand('손세탁', '40℃를 넘지 않는 물에 살살 눌러 빨아요. 비비거나 짜지 않아요.'),
  noWash('물세탁 금지', '집에서 물에 빨지 않아요.'),
  bleach('표백 가능', '빈 세모는 어떤 표백제든 쓸 수 있다는 뜻이에요.'),
  bleachOxygen('산소계 표백만', '빗금 두 줄은 산소계만. 락스 같은 염소계는 안 돼요.'),
  noBleach('표백 금지', '표백제를 쓰지 않아요. 표백 성분이 든 세제도 피해요.'),
  tumble('건조기 80℃', '점 둘은 보통 온도로 건조기를 쓸 수 있다는 뜻이에요.'),
  tumbleLow('건조기 60℃', '점 하나는 낮은 온도로만 건조기를 써요.'),
  noTumble('건조기 금지', '건조기에 넣지 않아요.'),
  lineDry('걸어서 말리기', '세로줄은 옷걸이나 줄에 걸어 말리라는 뜻이에요.'),
  lineShade('그늘에 걸기', '왼쪽 위 빗금은 그늘. 걸어서 그늘에 말려요.'),
  flatDry('펴서 말리기', '가로줄은 평평하게 펴서 말리라는 뜻이에요.'),
  flatShade('그늘에 펴기', '왼쪽 위 빗금은 그늘. 펴서 그늘에 말려요.'),
  ironHigh('다림질 200℃', '점 셋은 높은 온도. 면과 마에 맞아요.'),
  ironMid('다림질 150℃', '점 둘은 중간 온도. 울과 실크에 맞아요.'),
  ironLow('다림질 110℃', '점 하나는 낮은 온도. 스팀 없이 다려요.'),
  noIron('다림질 금지', '다리미를 대지 않아요.'),
  dryClean('드라이 가능', '동그라미는 세탁소. P와 F는 세탁소가 쓰는 용제의 종류예요.'),
  noDryClean('드라이 금지', '드라이클리닝을 맡기지 않아요.');

  const CareSign(this.label, this.meaning);

  final String label;
  final String meaning;
}

/// 라벨 읽기 화면의 묶음 — 라벨에 적히는 차례(빨기 · 표백 · 말리기 · 다림질 · 드라이)
const careSignGroups = <String, List<CareSign>>{
  '물세탁': [
    CareSign.wash40,
    CareSign.wash30,
    CareSign.wash30Mild,
    CareSign.wash30Wool,
    CareSign.hand,
    CareSign.noWash,
  ],
  '표백': [CareSign.bleach, CareSign.bleachOxygen, CareSign.noBleach],
  '말리기': [
    CareSign.lineDry,
    CareSign.lineShade,
    CareSign.flatDry,
    CareSign.flatShade,
    CareSign.tumble,
    CareSign.tumbleLow,
    CareSign.noTumble,
  ],
  '다림질': [
    CareSign.ironHigh,
    CareSign.ironMid,
    CareSign.ironLow,
    CareSign.noIron,
  ],
  '드라이클리닝': [CareSign.dryClean, CareSign.noDryClean],
};

/// 천이나 물건의 갈래마다 하나씩 있는 돌보기 방법
enum CareKind {
  woolCoat(
    '울 겉옷',
    key: '입은 날은 솔질, 세탁소는 한 철에 한두 번.',
    signs: [
      CareSign.noWash,
      CareSign.noTumble,
      CareSign.ironMid,
      CareSign.dryClean,
    ],
    wash: '드라이클리닝을 맡겨요.',
    dry: '입고 나면 바람이 통하는 곳에 걸어 둬요.',
    store: '어깨가 넓은 옷걸이에, 숨 쉬는 천 커버를 씌워요.',
    donts: ['세탁소 비닐째 넣어 두기', '젖은 채로 옷장에 넣기'],
    often: '한 철에 한두 번',
    washable: false,
    title: '이렇게 돌봐요',
  ),
  tailored(
    '재킷과 트렌치코트',
    key: '모양이 잡힌 겉옷은 세탁소에 맡기는 편이 안전해요.',
    signs: [
      CareSign.noWash,
      CareSign.noTumble,
      CareSign.ironMid,
      CareSign.dryClean,
    ],
    wash: '드라이클리닝이 기본이에요. 라벨에 물세탁이 있으면 약한 코스로.',
    dry: '입고 나면 하루쯤 걸어서 바람을 쐬어요.',
    store: '어깨가 넓은 옷걸이에 걸어요.',
    donts: ['라벨을 안 보고 물에 빨기', '세탁소 비닐째 넣어 두기'],
    often: '한 철에 한두 번',
    washable: false,
    title: '이렇게 돌봐요',
  ),
  cashmere(
    '캐시미어',
    key: '미지근한 물에 담가 살살 눌러 빨아요.',
    signs: [
      CareSign.hand,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.flatShade,
    ],
    wash: '울 전용 중성세제로 손세탁. 10분쯤 담갔다 헹궈요.',
    water: '30℃쯤 미지근하게',
    dry: '수건으로 눌러 물기를 빼고, 그늘에 펴서 말려요.',
    store: '깨끗이 빨아 접어서 보관해요.',
    donts: ['비비거나 비틀어 짜기', '옷걸이에 걸어 두기'],
    often: '서너 번 입고 한 번',
  ),
  knit(
    '니트',
    key: '울코스로 빨고, 꼭 펴서 말려요.',
    signs: [
      CareSign.wash30Wool,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.flatShade,
    ],
    wash: '뒤집어 울 전용 중성세제로. 울코스나 손세탁이 좋아요.',
    water: '30℃쯤 미지근하게',
    dry: '모양을 잡아 그늘에 펴서 말려요.',
    store: '접어서 넣어요. 걸면 어깨가 늘어나요.',
    donts: ['비틀어 짜기', '건조기에 넣기'],
    often: '서너 번 입고 한 번',
  ),
  tee(
    '면 티셔츠',
    key: '뒤집어서 빨면 프린트와 색이 오래가요.',
    signs: [
      CareSign.wash30,
      CareSign.bleachOxygen,
      CareSign.tumbleLow,
      CareSign.lineShade,
    ],
    wash: '뒤집어서 세탁기 표준 코스로.',
    water: '30℃쯤',
    dry: '탁탁 털어 그늘에 걸어요.',
    store: '접어서 보관하면 목이 덜 늘어나요.',
    donts: ['프린트 위를 바로 다리기', '뜨거운 건조기에 오래 돌리기'],
    often: '입을 때마다',
  ),
  sweat(
    '맨투맨과 스웨트',
    key: '뒤집고, 지퍼와 끈을 정리해서 빨아요.',
    signs: [
      CareSign.wash30,
      CareSign.bleachOxygen,
      CareSign.tumbleLow,
      CareSign.lineShade,
    ],
    wash: '뒤집어서 세탁기 표준 코스로.',
    water: '30℃쯤',
    dry: '탁탁 털어, 두꺼운 곳을 펴서 그늘에 걸어요.',
    store: '접어서 보관해요.',
    donts: ['프린트 위를 바로 다리기', '뜨거운 건조기에 오래 돌리기'],
    often: '두세 번 입고 한 번',
  ),
  shirt(
    '셔츠',
    key: '목과 소매 끝에 먼저 세제를 묻혀 두세요.',
    signs: [
      CareSign.wash40,
      CareSign.bleachOxygen,
      CareSign.lineDry,
      CareSign.ironMid,
    ],
    wash: '단추를 풀고 세탁망에 넣어 세탁기로.',
    water: '30~40℃',
    dry: '짧게 탈수하고, 옷걸이에 걸어 주름을 펴요.',
    store: '맨 위 단추를 채워 걸어요.',
    donts: ['탈수를 오래 하기', '얼룩이 남은 채 다리기'],
    often: '한두 번 입고 한 번',
  ),
  denim(
    '데님',
    key: '뒤집어 찬물에. 자주 빨지 않아도 돼요.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.lineShade,
    ],
    wash: '단추와 지퍼를 잠그고 뒤집어서 약한 코스로.',
    water: '찬물',
    dry: '뒤집은 채로 그늘에 걸어요.',
    store: '다 마르면 접거나 걸어요.',
    donts: ['뜨거운 물에 빨기', '건조기에 넣기'],
    often: '바지는 열 번쯤 입고, 셔츠는 더 자주',
  ),
  slacks(
    '슬랙스',
    key: '뒤집어서 약하게. 울이 섞였으면 세탁소로.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noTumble,
      CareSign.lineShade,
      CareSign.ironLow,
    ],
    wash: '뒤집어 세탁망에 넣고 약한 코스로.',
    water: '30℃ 이하',
    dry: '줄을 맞춰 바지걸이에 걸어요.',
    store: '줄을 따라 접어서 걸어요.',
    donts: ['천 없이 바로 다리기', '건조기에 넣기'],
    often: '서너 번 입고 한 번',
  ),
  woolBottom(
    '울 바지와 치마',
    key: '물에 줄기 쉬워요. 세탁소가 안전해요.',
    signs: [
      CareSign.noWash,
      CareSign.noTumble,
      CareSign.ironMid,
      CareSign.dryClean,
    ],
    wash: '드라이클리닝을 맡겨요. 라벨에 손세탁이 있으면 울 전용 세제로.',
    dry: '입고 나면 하루쯤 걸어서 바람을 쐬어요.',
    store: '줄을 따라 걸고, 숨 쉬는 천 커버를 씌워요.',
    donts: ['천 없이 바로 다리기', '세탁소 비닐째 넣어 두기'],
    often: '한 철에 한두 번',
    washable: false,
    title: '이렇게 돌봐요',
  ),
  bottom(
    '바지와 치마',
    key: '지퍼를 잠그고 뒤집어서 약하게 빨아요.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noBleach,
      CareSign.lineShade,
      CareSign.ironLow,
    ],
    wash: '뒤집어 세탁망에 넣고 약한 코스로.',
    water: '30℃ 이하',
    dry: '허리를 집어 그늘에 걸어요.',
    store: '주름이 있는 옷은 걸어서 보관해요.',
    donts: ['천 없이 바로 다리기', '뜨거운 물에 빨기'],
    often: '서너 번 입고 한 번',
  ),
  dress(
    '원피스',
    key: '세탁망에 넣어 약하게. 장식이 있으면 손세탁.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.lineShade,
    ],
    wash: '지퍼와 끈을 정리해 세탁망에 넣어요.',
    water: '30℃ 이하',
    dry: '어깨가 넓은 옷걸이에 걸어 그늘에.',
    store: '끈이 늘어나면 접어서 보관해요.',
    donts: ['세탁망 없이 돌리기', '건조기에 넣기'],
    often: '두세 번 입고 한 번',
  ),
  down(
    '패딩',
    key: '드라이보다 물세탁이 좋아요. 유연제는 빼요.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noBleach,
      CareSign.tumbleLow,
      CareSign.noIron,
    ],
    wash: '지퍼를 잠그고 다운 전용 세제나 중성세제로. 드라이 표시만 있으면 세탁소로.',
    water: '30℃쯤 미지근하게',
    dry: '낮은 온도의 건조기나 그늘에서 속까지. 두드려 뭉친 곳을 풀어요.',
    store: '다 마른 뒤 눌리지 않게 헐렁하게 넣어요.',
    donts: ['섬유유연제 넣기', '덜 마른 채 보관하기'],
    often: '한 철에 한 번',
  ),
  fleece(
    '플리스',
    key: '유연제 없이 찬물에, 뜨거운 열은 피해요.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noBleach,
      CareSign.lineShade,
      CareSign.noIron,
    ],
    wash: '지퍼를 잠그고 뒤집어, 순한 세제로 약하게.',
    water: '찬물~30℃',
    dry: '그늘에 걸면 금방 말라요.',
    store: '눌리지 않게 넣어요.',
    donts: ['섬유유연제 넣기', '뜨거운 물이나 다리미 대기'],
    often: '여러 번 입고 한 번',
  ),
  leather(
    '가죽옷',
    key: '물에 빨지 않고, 마른 천으로 닦아요.',
    signs: [
      CareSign.noWash,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.noIron,
    ],
    wash: '마른 천으로 닦아요. 큰 얼룩은 가죽 전문 세탁소로.',
    dry: '젖었으면 톡톡 닦아 실온에서 천천히.',
    store: '걸어 두고 햇빛을 피해요.',
    donts: ['드라이어나 난로로 말리기', '비닐에 넣어 두기'],
    often: '진짜 가죽이면 1년에 한두 번 가죽 크림',
    washable: false,
    title: '이렇게 돌봐요',
  ),
  suede(
    '스웨이드',
    key: '물 대신 스웨이드 솔로 결을 살려요.',
    signs: [
      CareSign.noWash,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.noIron,
    ],
    wash: '마른 솔로 먼지를 털고, 얼룩은 전용 지우개로.',
    dry: '젖었으면 눌러 닦고 실온에서 말린 뒤 솔질해요.',
    store: '눌리지 않게, 햇빛이 없는 곳에.',
    donts: ['가죽 크림이나 기름 바르기', '비 오는 날 그냥 나가기'],
    often: '쓰고 난 뒤 가볍게 솔질',
    washable: false,
    title: '이렇게 돌봐요',
  ),
  shearling(
    '양털과 퍼',
    key: '집에서 빨지 말고 전문점에 맡겨요.',
    signs: [
      CareSign.noWash,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.noIron,
    ],
    wash: '가죽과 모피를 다루는 전문점으로. 인조털은 라벨을 봐요.',
    dry: '젖었으면 털어서 실온에서 천천히.',
    store: '눌리지 않게, 바람이 통하는 곳에.',
    donts: ['물에 담그기', '뜨거운 바람 쐬기'],
    often: '더러워졌을 때만',
    washable: false,
    title: '이렇게 돌봐요',
  ),
  linen(
    '린넨',
    key: '미지근한 물에 약하게, 넉넉히 헹궈요.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noTumble,
      CareSign.lineShade,
      CareSign.ironMid,
    ],
    wash: '물을 넉넉히 받아 약한 코스로.',
    water: '30℃쯤 미지근하게',
    dry: '덜 말랐을 때 손으로 펴서 걸어요.',
    store: '다 마르면 걸어서 보관해요.',
    donts: ['빨래를 가득 채워 돌리기', '뜨거운 건조기에 넣기'],
    often: '한두 번 입고 한 번',
  ),
  silk(
    '실크와 새틴',
    key: '손으로 빠르게 빨고, 수건으로 물기를 눌러요.',
    signs: [
      CareSign.hand,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.lineShade,
    ],
    wash: '중성세제로 짧게 손세탁. 드라이 표시만 있으면 세탁소로.',
    water: '찬물~30℃',
    dry: '수건으로 눌러 물기를 빼고 그늘에 걸어요.',
    store: '햇빛이 없는 곳에 걸어요.',
    donts: ['비틀어 짜기', '햇볕에 말리기'],
    often: '한두 번 입고 한 번',
  ),
  sport(
    '운동복',
    key: '유연제는 빼요. 땀을 말리는 힘이 떨어져요.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noBleach,
      CareSign.lineShade,
      CareSign.noDryClean,
    ],
    wash: '뒤집어서 중성세제로, 약한 코스나 기능성 코스로.',
    water: '25~30℃',
    dry: '그늘에 걸어요. 금방 말라요.',
    store: '땀이 밴 채로 가방에 두지 않아요.',
    donts: ['섬유유연제 넣기', '표백제 쓰기'],
    often: '땀을 흘렸으면 바로',
  ),
  windbreaker(
    '바람막이',
    key: '중성세제로 살살. 유연제와 드라이는 피해요.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noBleach,
      CareSign.lineShade,
      CareSign.noDryClean,
    ],
    wash: '지퍼를 잠그고 중성세제로 약하게.',
    water: '25~30℃',
    dry: '물기를 털어 그늘에 걸어요.',
    store: '꽉 접지 말고 걸어 둬요.',
    donts: ['섬유유연제 넣기', '세게 비벼 빨기'],
    often: '더러워졌을 때',
  ),
  outer(
    '겉옷',
    key: '안쪽 라벨부터 보고, 모르면 세탁소에 물어봐요.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.lineShade,
    ],
    wash: '물세탁 표시가 있으면 지퍼를 잠그고 약한 코스로.',
    water: '30℃ 이하',
    dry: '모양을 잡아 그늘에 걸어요.',
    store: '깨끗이 해서 넓은 옷걸이에 걸어요.',
    donts: ['라벨을 안 보고 물에 빨기', '뜨거운 건조기에 넣기'],
    often: '한 철에 한두 번',
  ),
  fabricBag(
    '천 가방',
    key: '얼룩진 곳만 손으로 빨아요.',
    signs: [
      CareSign.hand,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.lineShade,
    ],
    wash: '속을 비우고, 중성세제를 묻힌 천으로 두드려요.',
    water: '찬물',
    dry: '모양을 펴서 그늘에 말려요.',
    store: '속에 종이를 넣어 세워 둬요.',
    donts: ['뜨거운 물에 담그기', '건조기에 넣기'],
    often: '더러워졌을 때',
    title: '이렇게 돌봐요',
  ),
  leatherBag(
    '가죽 가방과 소품',
    key: '마른 천으로 닦고, 물이 닿으면 바로 눌러 닦아요.',
    signs: [
      CareSign.noWash,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.noIron,
    ],
    wash: '마른 천으로 닦아요. 손때는 가죽 클리너를 조금만.',
    dry: '젖었으면 실온에서 천천히.',
    store: '모양을 잡아 천 주머니에 넣어요.',
    donts: ['물에 적셔 빨기', '난로나 드라이어로 말리기'],
    often: '진짜 가죽이면 1년에 한두 번 가죽 크림',
    washable: false,
    title: '이렇게 돌봐요',
  ),
  bag(
    '가방',
    key: '겉은 마른 천으로, 안쪽은 털어서 비워요.',
    signs: [CareSign.noWash, CareSign.noBleach, CareSign.noTumble],
    wash: '마른 천으로 먼저. 남은 때는 꼭 짠 천으로 닦아요.',
    dry: '그늘에서 입구를 열어 말려요.',
    store: '속을 채워 세워 둬요.',
    donts: ['통째로 물에 담그기', '햇볕에 오래 두기'],
    often: '더러워졌을 때',
    washable: false,
    title: '이렇게 돌봐요',
  ),
  sneakers(
    '스니커즈',
    key: '세탁기 말고, 부드러운 솔로 손세탁.',
    signs: [CareSign.hand, CareSign.noBleach, CareSign.noTumble],
    wash: '끈을 빼고, 순한 세제를 푼 물과 솔로 닦아요.',
    water: '미지근한 물',
    dry: '속에 종이를 채워 그늘에서 하룻밤.',
    store: '다 마른 뒤 신발장에.',
    donts: ['세탁기나 건조기에 넣기', '덜 마른 채로 신기'],
    often: '더러워졌을 때',
    title: '이렇게 돌봐요',
  ),
  boots(
    '부츠',
    key: '흙을 털고, 젖었으면 속부터 말려요.',
    signs: [CareSign.noWash, CareSign.noBleach, CareSign.noTumble],
    wash: '솔로 흙을 털고 마른 천으로 닦아요.',
    dry: '속에 종이를 채워 실온에서 천천히.',
    store: '목이 꺾이지 않게 속을 채워 세워요.',
    donts: ['난로 옆에서 말리기', '젖은 채로 신발장에 넣기'],
    often: '신은 뒤 가볍게 솔질',
    washable: false,
    title: '이렇게 돌봐요',
  ),
  shoes(
    '구두와 샌들',
    key: '신은 뒤 닦고, 하루는 쉬게 해요.',
    signs: [CareSign.noWash, CareSign.noBleach, CareSign.noTumble],
    wash: '마른 천으로 먼지를 닦아요. 가죽이면 크림을 조금.',
    dry: '젖었으면 종이를 채워 실온에서.',
    store: '슈트리나 종이로 모양을 잡아요.',
    donts: ['물에 담그기', '뜨거운 바람으로 말리기'],
    often: '신은 뒤 가볍게',
    washable: false,
    title: '이렇게 돌봐요',
  ),
  cap(
    '모자',
    key: '챙이 구겨지지 않게, 땀이 밴 곳만 손으로.',
    signs: [
      CareSign.hand,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.flatShade,
    ],
    wash: '이마 닿는 안쪽을 순한 세제와 솔로 닦아요.',
    water: '찬물~미지근한 물',
    dry: '수건을 뭉쳐 넣어 모양을 잡고 그늘에.',
    store: '눌리지 않게 둬요.',
    donts: ['세탁기에 그냥 넣기', '건조기에 넣기'],
    often: '땀이 뱄을 때',
  ),
  knitSmall(
    '비니와 니트 장갑',
    key: '미지근한 물에 눌러 빨고 펴서 말려요.',
    signs: [
      CareSign.hand,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.flatShade,
    ],
    wash: '울 전용 중성세제로 손세탁.',
    water: '30℃쯤 미지근하게',
    dry: '수건으로 눌러 물기를 빼고 펴서 그늘에.',
    store: '접어서 보관해요.',
    donts: ['비틀어 짜기', '집게로 집어 걸기'],
    often: '한 철에 몇 번',
  ),
  scarf(
    '머플러',
    key: '손으로 살살 빨고, 술은 빗어서 말려요.',
    signs: [
      CareSign.hand,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.flatShade,
    ],
    wash: '울 전용 중성세제로 손세탁. 드라이 표시만 있으면 세탁소로.',
    water: '30℃쯤 미지근하게',
    dry: '수건으로 눌러 물기를 빼고 펴서 그늘에.',
    store: '깨끗이 빨아 접어서 보관해요.',
    donts: ['비틀어 짜기', '고리에 오래 걸어 두기'],
    often: '한 철에 한두 번',
  ),
  top(
    '윗옷',
    key: '뒤집어서 약하게 빨면 크게 틀리지 않아요.',
    signs: [
      CareSign.wash30Mild,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.lineShade,
    ],
    wash: '뒤집어 세탁망에 넣고 약한 코스로.',
    water: '30℃ 이하',
    dry: '모양을 잡아 그늘에 말려요.',
    store: '늘어나는 옷은 접어서 보관해요.',
    donts: ['라벨을 안 보고 삶기', '뜨거운 건조기에 넣기'],
    often: '한두 번 입고 한 번',
  ),
  socks(
    '양말과 스타킹',
    key: '뒤집어서 세탁망에 모아 빨아요.',
    signs: [
      CareSign.wash30,
      CareSign.noBleach,
      CareSign.noTumble,
      CareSign.lineShade,
    ],
    wash: '짝을 맞춰 세탁망에. 스타킹은 손으로 살살.',
    water: '30℃쯤',
    dry: '발끝 쪽을 집어 그늘에 걸어요.',
    store: '목을 뒤집어 묶지 말고 접어요.',
    donts: ['고무 쪽을 당겨 짜기', '건조기에 넣기'],
    often: '신을 때마다',
  ),
  accessory(
    '그 밖의 소품',
    key: '천이면 손으로 살살, 단단하면 닦아요.',
    signs: [CareSign.hand, CareSign.noBleach, CareSign.noTumble],
    wash: '물세탁 표시가 있을 때만 손세탁. 넥타이는 세탁소로.',
    water: '찬물',
    dry: '모양을 잡아 그늘에 말려요.',
    store: '눌리지 않게 따로 넣어요.',
    donts: ['라벨을 안 보고 물에 담그기', '건조기에 넣기'],
    often: '더러워졌을 때',
    title: '이렇게 돌봐요',
  ),
  small(
    '안경과 액세서리',
    key: '빨지 않고 부드러운 천으로 닦아요.',
    signs: [CareSign.noWash, CareSign.noBleach, CareSign.noTumble],
    wash: '부드러운 마른 천으로 닦아요.',
    dry: '물이 닿으면 바로 닦아요.',
    store: '서로 긁히지 않게 따로 넣어요.',
    donts: ['거친 휴지로 문지르기', '물에 담가 두기'],
    often: '쓴 뒤 가볍게',
    washable: false,
    title: '이렇게 돌봐요',
  );

  const CareKind(
    this.label, {
    required this.key,
    required this.signs,
    required this.wash,
    this.water = '',
    required this.dry,
    required this.store,
    required this.donts,
    required this.often,
    this.washable = true,
    this.title = '이렇게 빨아요',
  });

  final String label;
  final String key; // 꼭 기억할 한 문장
  final List<CareSign> signs; // 3~4개
  final String wash;
  final String water; // 물에 빨지 않으면 ''
  final String dry;
  final String store;
  final List<String> donts; // 늘 두 가지
  final String often;
  final bool washable;
  final String title;
}

/// 옷 한 벌의 세탁법
class CareGuide {
  const CareGuide(this.kind, {required this.guessed, this.colorTip = ''});

  final CareKind kind;
  final bool guessed; // 이름에 천이나 모양을 알려 주는 낱말이 있었는지
  final String colorTip; // 색 때문에 더 조심할 것 (없으면 '')

  /// 짐작이라는 것을 솔직히 알리는 한 줄
  String get note =>
      guessed ? '이름으로 짐작했어요. 옷 안쪽 라벨이 먼저예요.' : '이름만으로는 천을 몰라요. 옷 안쪽 라벨이 먼저예요.';
}

// 이름의 낱말 → 갈래. 위에서부터 먼저 맞는 것을 쓰므로 뚜렷한 천이 앞에 온다.
// '퍼'는 지퍼 · 퍼프 · 슬리퍼에도 들어 있어 따로 떨어진 낱말일 때만, '울'도 올리브와 헷갈리지 않게 본다.
final _fur = RegExp(
  r'무스탕|양털|쉬어링|시어링|모피|밍크|에코퍼|페이크퍼|(^| )퍼( |$|자켓|재킷|코트|조끼)|shearling|\bfur\b',
);
final _suede = RegExp(r'스웨이드|누벅|세무|suede|nubuck');
final _leather = RegExp(r'레더|가죽|라이더|페이턴트|에나멜|크로크|leather');
final _wool = RegExp(
  r'(^| )울( |$|\d|코트|자켓|재킷|혼방|블렌드|니트|바지|슬랙스|치마)|핸드메이드 ?코트|모직|램스울|메리노|알파카|트위드|피코트|더플|wool|tweed',
);
final _tailored = RegExp(r'블레이저|트렌치|글렌체크|더블 ?자켓|더블 ?재킷|수트|정장|blazer|trench');
final _knit = RegExp(
  r'니트|스웨터|가디건|카디건|앙고라|모헤어|목폴라|폴라티|터틀넥|knit|sweater|cardigan',
);
final _sport = RegExp(r'트랙|유니폼|트레이닝|레깅스|기능성|져지|저지|요가|러닝|track|legging|jersey');
final _sweat = RegExp(r'맨투맨|후드|스웨트|조거|집업|sweatshirt|hoodie|jogger');
// '반팔티 · 흰 티'처럼 줄여 쓴 이름도 받되, '후드티 · 파티 · 시티'의 티는 아니다
final _tee = RegExp(
  r'티셔츠|카라티|피케|민소매|나시|롱슬리브|탱크탑|(?<![후드파시리])티( |$)|t-?shirt|\btee\b|polo',
);
final _canvas = RegExp(r'캔버스|에코백|데님|나일론|코튼|패브릭|canvas|nylon|eco ?bag');
final _boots = RegExp(r'부츠|워커|boots?');
final _dressShoes = RegExp(
  r'구두|더비|로퍼|플랫|펌프스|힐|메리제인|모카신|뮬|샌들|슬링백|보트슈즈|슬리퍼|loafer|derby|heel|sandal|flats?',
);
final _sneakers = RegExp(r'스니커즈|운동화|러닝화|러너|sneakers?|runner');
final _silk = RegExp('실크|새틴|silk|satin');
final _hard = RegExp(
  r'선글라스|안경|시계|목걸이|반지|귀걸이|팔찌|브로치|헤어핀|키링|sunglass|watch|necklace|\bring\b',
);

/// 이 옷의 세탁법. 천을 알려 주는 낱말이 없으면 종류와 두께로 무난한 방법을 고른다
CareGuide careOf(Item item) {
  final name = item.name.toLowerCase();
  final found = _byName(name, item);
  final kind = found ?? _byCategory(item);
  return CareGuide(
    kind,
    guessed: found != null,
    colorTip: _colorTip(kind, item),
  );
}

CareKind? _byName(String name, Item item) {
  bool has(Pattern p) => name.contains(p);
  final shoes = item.category == '신발';
  final point = item.category == '포인트';

  if (point && has(_hard)) return CareKind.small;
  if (has(_fur)) return CareKind.shearling;
  if (has(_suede)) return CareKind.suede;
  if (shoes) {
    if (has(_sneakers)) return CareKind.sneakers;
    if (has(_boots)) return CareKind.boots;
    return has(_dressShoes) ? CareKind.shoes : null;
  }
  if (has(_leather)) return point ? CareKind.leatherBag : CareKind.leather;
  if (has(RegExp('캐시미어|cashmere'))) return CareKind.cashmere;
  if (point) {
    if (has(_silk)) return CareKind.silk;
    if (has(RegExp('양말|삭스|스타킹|타이즈|sock'))) return CareKind.socks;
    if (has(RegExp('머플러|목도리|스카프|scarf|muffler'))) return CareKind.scarf;
    if (has(RegExp('비니|장갑|beanie|glove'))) return CareKind.knitSmall;
    if (has(RegExp(r'캡|모자|베레|햇|\bcap\b|\bhat\b'))) return CareKind.cap;
    if (has(_canvas)) return CareKind.fabricBag;
    return has(RegExp(r'가방|백팩|백$|백 |클러치|파우치|bag|backpack'))
        ? CareKind.bag
        : null;
  }
  final outer = item.category == '아우터';
  if (outer && has(RegExp('다운|구스|오리털|거위털|down'))) return CareKind.down;
  if (has(RegExp('패딩|푸퍼|puffer'))) return CareKind.down;
  if (has(RegExp('플리스|후리스|뽀글이|폴라폴리스|fleece'))) return CareKind.fleece;
  if (has(RegExp('바람막이|윈드브레이커|아노락|windbreaker'))) {
    return CareKind.windbreaker;
  }
  if (has(RegExp('데님|청바지|청자켓|청재킷|청치마|[연중진흑]청|denim|jeans?'))) {
    return CareKind.denim;
  }
  if (has(RegExp('린넨|리넨|마 혼방|linen'))) return CareKind.linen;
  if (has(_silk)) return CareKind.silk;
  if (outer) {
    if (has(_tailored)) return CareKind.tailored;
    if (has(_wool)) return CareKind.woolCoat;
    if (has(RegExp('코트|coat'))) {
      return item.warmth >= 3 ? CareKind.woolCoat : CareKind.tailored;
    }
  }
  if (item.category == '하의' && has(_wool)) return CareKind.woolBottom;
  if (has(_knit) || (!outer && has(_wool))) return CareKind.knit;
  if (has(RegExp('슬랙스|slacks|trousers'))) return CareKind.slacks;
  if (has(_sport)) return CareKind.sport;
  // 겉옷 칸에 넣은 후드 집업도 스웨트 천이다
  if (outer) return has(RegExp('후드 ?집업|스웨트')) ? CareKind.sweat : null;
  if (has(_tee)) return CareKind.tee;
  if (has(RegExp('셔츠|블라우스|남방|shirt|blouse'))) return CareKind.shirt;
  if (has(_sweat)) return CareKind.sweat;
  // 이름에 면이라고 적힌 바지에 '천을 몰라요'라고 하지 않는다
  return item.category == '하의' && has(RegExp('코튼|치노|면 ?바지|cotton|chino'))
      ? CareKind.bottom
      : null;
}

CareKind _byCategory(Item item) => switch (item.category) {
  '상의' when item.look == '운동' => CareKind.sport,
  '하의' when item.look == '운동' => CareKind.sport,
  '상의' => CareKind.top,
  '하의' => CareKind.bottom,
  '원피스' => CareKind.dress,
  '아우터' => CareKind.outer,
  '신발' => CareKind.shoes,
  _ => CareKind.accessory,
};

/// 물에 빠는 옷만 색을 본다. 희거나, 진하거나, 새 데님이면 따로 빨라고 알려 준다
String _colorTip(CareKind kind, Item item) {
  const notCloth = {CareKind.sneakers, CareKind.fabricBag};
  if (!kind.washable || notCloth.contains(kind)) return '';
  final light = item.swatch.computeLuminance();
  if (kind == CareKind.denim && light < 0.12) {
    return '새로 산 진한 데님은 물이 빠져요. 처음엔 꼭 따로 빨아요.';
  }
  // 사진에서 뽑은 흰색은 그늘 때문에 회색에 가깝다 → 이름의 흰색도 본다
  final pale = RegExp('화이트|흰|아이보리|크림|white|ivory').hasMatch(item.name);
  if (light > 0.62 || (pale && light > 0.35)) return '밝은 옷끼리 모아 빨아야 물들지 않아요.';
  if (light < 0.06) return '어두운 옷끼리 모아, 뒤집어서 빨아요.';
  return '';
}

/// 얼룩 하나의 응급처치. 순서는 늘 셋
class Stain {
  const Stain(this.name, this.steps, {required this.avoid});

  final String name;
  final List<String> steps;
  final String avoid;
}

const stains = [
  Stain('커피', [
    '휴지로 꾹 눌러 흡수해요.',
    '찬물을 얼룩 뒤쪽에서 흘려보내요.',
    '세제를 조금 묻혀 두드리고, 헹군 뒤 빨아요.',
  ], avoid: '문지르면 번져요.'),
  Stain('김치 국물', [
    '건더기를 걷어 내고 찬물로 헹궈요.',
    '주방세제를 묻혀 살살 문질러요.',
    '헹군 뒤 빨아요. 라벨이 괜찮다면 산소계 표백제를 더해요.',
  ], avoid: '솔로 세게 문지르면 색이 박혀요.'),
  Stain('파운데이션', [
    '휴지로 살짝 걷어 내요.',
    '기름 얼룩이라 주방세제를 바로 묻혀 살살 풀어요.',
    '라벨이 허락하는 가장 따뜻한 물로 빨아요.',
  ], avoid: '문지르면 넓게 번져요.'),
  Stain('볼펜', [
    '얼룩을 휴지 위에 뒤집어 놓아요.',
    '소독용 알코올을 면봉에 묻혀 뒤에서 톡톡 두드려요.',
    '휴지를 갈아 가며 되풀이하고, 헹군 뒤 빨아요.',
  ], avoid: '안 지워지는 잉크도 있어요. 알코올은 불 가까이에서 쓰지 않아요.'),
  Stain('땀', [
    '벗자마자 미지근한 물에 헹궈요.',
    '세제를 푼 물에 30분 넘게 담가 둬요.',
    '누레졌으면 산소계 표백제로. 라벨부터 확인해요.',
  ], avoid: '락스를 쓰면 더 누레질 수 있어요.'),
];

/// 아래 순서를 따라도 되는 옷 — 물에 약한 천은 집에서 손대지 않게 먼저 말한다
const stainScope = '물에 빨 수 있는 옷만. 울, 실크, 가죽은 세탁소로.';

/// 어떤 얼룩이든 지킬 것
const stainRule = '안 보이는 곳에 먼저 시험하고, 얼룩이 남았으면 건조기와 다리미는 미뤄요.';

/// 가장 중요한 안전 안내
const bleachWarning = '락스는 식초, 구연산, 암모니아, 알코올과 절대 섞지 마세요. 독한 가스가 나와요.';
