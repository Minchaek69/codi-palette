// 쇼핑몰 검색 주소 — 색 이름과 옷 종류만으로 만든다. 열기는 link_opener.dart가 맡고, 결과는 그 쇼핑몰에서 본다.
// 주소는 실제로 열어 검색어가 들어간 결과 쪽이 나오는 것만 넣었다 (네이버 쇼핑은 로그인 화면으로 넘어가 뺐다).

/// 쇼핑몰 하나의 검색 결과 주소
typedef ShopLink = ({String shop, String url});

/// [words](예: 네이비 슬랙스)를 찾는 쇼핑몰 주소들
List<ShopLink> shopLinks(String words) => [
  (
    shop: '무신사',
    url: '${Uri.https('www.musinsa.com', '/search/goods', {'keyword': words})}',
  ),
  (
    shop: '29CM',
    url: '${Uri.https('www.29cm.co.kr', '/store/search', {'keyword': words})}',
  ),
  (
    shop: 'W컨셉',
    url: '${Uri.https('display.wconcept.co.kr', '/search', {'kwd': words})}',
  ),
];
