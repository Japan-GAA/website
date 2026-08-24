#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

cat > src/pages/history.astro <<'EOF'
---
import Photo from "../components/Photo.astro";
import { PHOTOS } from "../config/photos.js";
import Base from "../layouts/Base.astro";
---
<Base lang="en" pageKey="history"
  title="History — Japan GAA | Gaelic Football in Tokyo since 1995"
  description="The history of Japan GAA, the Japan branch of the Gaelic Athletic Association, founded in 1995 and playing Gaelic football in Tokyo ever since.">

  <div class="wrap prose">
    <header class="pagehead">
      <h1>About</h1>
      <p class="hero__lede">The history of Japan GAA.</p>
    </header>

    <Photo src={PHOTOS.history} alt="Japan GAA members at the club's 30th anniversary celebration at the Embassy of Ireland in Tokyo" caption="Japan GAA's 30th anniversary, celebrated at the Embassy of Ireland in Tokyo." wide />

    <h2>The History of Japan GAA</h2>

    <p>
      The Gaelic Athletic Association (GAA) was founded in Ireland in 1884 to
      promote Gaelic sports, principally Gaelic football, hurling and camogie,
      and Irish national identity. The Japan branch of the GAA was founded in 1995.
    </p>

    <p>
      Japan GAA is a non-profit volunteer organisation devoted to promoting
      international friendship and understanding in Japan and Asia, primarily
      through participation in Gaelic sports and Irish culture. Like other GAA
      clubs in Asia, Japan GAA has undergone several turnovers in membership
      throughout its history, but each year manages to pull together an excellent
      group of players. The club successfully rebuilt its membership and
      activities following the coronavirus pandemic.
    </p>

    <p>
      Over the years, members have come from many different countries beyond
      Ireland and Japan, including China, Malaysia, Australia, New Zealand,
      Canada, the USA, the UK, Germany, Sweden, Norway and Switzerland. The club
      has long worked to recruit members of the local community; the ladies'
      team has been predominantly made up of Japanese nationals for some years
      now. In recent years, the club has also welcomed an influx of Japanese
      university students, particularly to the men's teams.
    </p>

    <p>
      As the club has developed, Japan GAA has steadily increased its activities
      from a few months of preparation for the Asian Gaelic Games (AGG) to a full
      12-month calendar of sporting and social events. Members can be found
      training from early spring to late autumn, playing a full part in St.
      Patrick's Day events in March, hosting an international multi-sports day in
      May, attending the North Asian Gaelic Games (NAGG) in early summer and
      participating in Irish events across Japan throughout the year.
    </p>

    <p>
      Japan GAA has sent teams to every AGG since the competition's inception in
      1996 and to every NAGG since it began in 2008, with the exception of the
      2024 tournament, which coincided with our international sports day. We
      hosted the NAGG in 2010 and 2019. Over the years, we have had successes at
      every level in Asia. In 2016, the women's team won the Junior Cup at the
      Asian Gaelic Games, while the men's team won the North Asian Gaelic Games.
      The men's team went on to win the Intermediate Cup at the 2019 Asian Gaelic
      Games. At the 2025 Asian Gaelic Games, the men's A and B teams won two
      trophies, taking the Junior and Junior B competitions respectively.
    </p>

    <p>
      The year 2025 also marked the club's 30th anniversary, with the Embassy of
      Ireland hosting a celebration of 30 years of Japan GAA.
    </p>

    <p>
      Members have also travelled to Ireland to play for Asia representative
      teams at the GAA World Games. The women's team played a game at Croke Park,
      the premier stadium of Gaelic sports, in 2017. In 2026, Japan GAA sent 10
      men and four ladies to participate in the World Games as representatives
      of Asia.
    </p>
  </div>
</Base>
EOF

cat > src/pages/ja/history.astro <<'EOF'
---
import Photo from "../../components/Photo.astro";
import { PHOTOS } from "../../config/photos.js";
import Base from "../../layouts/Base.astro";
---
<Base lang="ja" pageKey="history"
  title="Japan GAAについて — 日本ゲーリック協会の沿革"
  description="日本ゲーリック協会（ジャパンGAA）の沿革。1995年に設立された非営利のボランティア団体です。">

  <div class="wrap prose">
    <header class="pagehead">
      <h1>Japan GAAについて</h1>
      <p class="hero__lede">ジャパンGAAの沿革。</p>
    </header>

    <Photo src={PHOTOS.history} alt="在日アイルランド大使館で行われたJapan GAA創立30周年の記念行事" caption="在日アイルランド大使館で行われた、Japan GAA創立30周年の記念行事。" wide />

    <h2>沿革</h2>

    <p>ゲーリック体育協会（GAA）は、ゲーリック・フットボール、ハーリング、カモギーを中心とするゲーリック・スポーツとアイルランドのアイデンティティを推進するため、1884年にアイルランドで設立されました。ジャパンGAAは1995年に設立されました。</p>

    <p>ジャパンGAAはボランティアによる非営利団体で、日本、そしてアジアで、主にゲーリック・スポーツとアイルランド文化を通して、国際交流や相互理解を進めていくことを目的として活動しています。他のアジアの各クラブと同様、ジャパンGAAも長い歴史の中でメンバーが何度も入れ替わりましたが、毎年、素晴らしい選手によるグループを作り上げてきました。また、新型コロナウイルスのパンデミック後には、クラブのメンバーと活動を再び立て直すことができました。</p>

    <p>ジャパンGAAの歴史を見ると、クラブ・メンバーはいくつもの国から集まってきました。一部の国を挙げると、アイルランド、日本、中国、マレーシア、オーストラリア、ニュージーランド、カナダ、アメリカ、イギリス、ドイツ、スウェーデン、ノルウェー、スイスなどです。クラブは長年、日本人メンバーの勧誘にも力を入れており、女子チームはここ数年、そのほとんどが日本人プレーヤーで構成されています。また近年では、特に男子チームに多くの日本人大学生が加入しています。</p>

    <p>ジャパンGAAは、かつてはアジアン・ゲーリック・ゲームス（Asian Gaelic Games／AGG）の前の数か月のみの活動でしたが、毎年少しずつ、一年を通してのさまざまなスポーツ・交流イベントへと活動の幅を広げてきました。メンバーは春の早い時期から晩秋までトレーニングを行い、3月のセント・パトリックス・デーのイベントに参加するほか、5月には国際マルチスポーツ・デーを主催し、初夏には北アジア・ゲーリック・ゲームス（North Asian Gaelic Games／NAGG）に出場しています。また、一年を通して日本各地で開催されるアイルランド関連のイベントにも参加しています。</p>

    <p>ジャパンGAAは、1996年に始まったAGGのすべての大会にチームを派遣してきました。また、2008年に始まったNAGGにも、ジャパンGAA主催の国際スポーツ・デーと日程が重なった2024年を除き、毎回参加しています。2010年と2019年にはNAGGを日本で開催しました。</p>

    <p>これまで、ジャパンGAAはアジアの各レベルで多くの成功を収めてきました。2016年には、女子チームがAGGのジュニア・カップで優勝し、男子チームもNAGGで優勝しました。2019年のAGGでは、男子チームがインターミディエイト・カップで優勝しました。さらに、2025年のAGGでは男子AチームとBチームがそれぞれジュニア大会とジュニアB大会で優勝し、二つのトロフィーを獲得しました。</p>

    <p>2025年はクラブの創立30周年にもあたり、駐日アイルランド大使館のご厚意により、ジャパンGAAの30周年記念式典が開催されました。</p>

    <p>クラブのメンバーは、GAAワールド・ゲームスでアジア代表チームの選手としてプレーするため、アイルランドにも渡っています。2017年には、女子チームがゲーリック・スポーツの最高峰のスタジアムであるクローク・パークで試合を行いました。2026年には、ジャパンGAAから男子10名と女子4名がアジア代表としてワールド・ゲームスに参加しました。</p>
  </div>
</Base>
EOF

echo "  ok   both history pages rewritten"
echo
npm run build 2>&1 | tail -4
