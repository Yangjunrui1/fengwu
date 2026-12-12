<!-- 节气卡与《东京梦华录》竖排引文，按日期推荐时令商品 -->
<script setup>
import { computed } from 'vue'
import { RouterLink } from 'vue-router'

const TERMS = [
  ['小寒', 1, 6], ['大寒', 1, 20], ['立春', 2, 4], ['雨水', 2, 19],
  ['惊蛰', 3, 6], ['春分', 3, 21], ['清明', 4, 5], ['谷雨', 4, 20],
  ['立夏', 5, 6], ['小满', 5, 21], ['芒种', 6, 6], ['夏至', 6, 21],
  ['小暑', 7, 7], ['大暑', 7, 23], ['立秋', 8, 8], ['处暑', 8, 23],
  ['白露', 9, 8], ['秋分', 9, 23], ['寒露', 10, 8], ['霜降', 10, 23],
  ['立冬', 11, 7], ['小雪', 11, 22], ['大雪', 12, 7], ['冬至', 12, 22]
]

const NOTES = {
  大雪: '仲冬始，宜围炉煮茶，一盏菊香暖手。',
  冬至: '京师最重此节，更易新衣，备办饮食。',
  小寒: '天寒地冻，宜温热饮食，枣糕配茶。',
  大寒: '岁末大寒，置办年货，门神新贴。',
  立春: '东风解冻，咬春尝新，年画换新。',
  雨水: '润物无声，宜清茶一盏。',
  惊蛰: '春雷始动，草木萌发。',
  春分: '昼夜均分，宜踏青寻花。',
  清明: '四野如市，踏青插柳。',
  谷雨: '雨生百谷，春茶当令。',
  立夏: '万物至此皆长大，宜清爽小食。',
  小满: '麦粒渐满，酸甜开胃。',
  芒种: '有芒之谷可种，时雨将至。',
  夏至: '白昼最长，宜清茶解暑。',
  小暑: '暑气渐盛，瓜果入馔。',
  大暑: '一年最热，宜酱菜配粥。',
  立秋: '凉风至，白露生，秋梨润燥。',
  处暑: '暑气至此而止，宜清润花茶。',
  白露: '露凝而白，菊始黄华。',
  秋分: '秋色平分，菊香满城。',
  寒露: '露气寒冷，宜花茶温养。',
  霜降: '霜打菊花开，赏菊正当时。',
  立冬: '水始冰，宜温补。',
  小雪: '天渐寒，围炉煮茶。'
}

const QUOTES = [
  {
    text: '八荒争凑，万国咸通。集四海之珍奇，皆归市易。',
    source: '《东京梦华录·序》'
  },
  {
    text: '夜市直至三更尽，才五更又复开张。',
    source: '《东京梦华录·马行街铺席》'
  }
]

const now = new Date()

const term = computed(() => {
  const y = now.getFullYear()
  let found = TERMS[TERMS.length - 1]

  for (const item of TERMS) {
    const date = new Date(y, item[1] - 1, item[2])
    if (date <= now) {
      found = item
    }
  }

  return found
})

const season = computed(() => {
  const month = now.getMonth() + 1

  if (month === 12 || month <= 2) {
    return 'winter'
  }
  if (month <= 5) {
    return 'spring'
  }
  if (month <= 8) {
    return 'summer'
  }
  return 'autumn'
})

const picks = computed(() => {
  const map = {
    winter: [
      { label: '黄河菊韵茶', keyword: '菊花茶' },
      { label: '桂花米糕', keyword: '桂花' },
      { label: '大宋龙团茶饼', keyword: '龙团' }
    ],
    spring: [
      { label: '汴绣并蒂莲香囊', keyword: '香囊' },
      { label: '年画明信片', keyword: '明信片' },
      { label: '州桥明月团扇', keyword: '团扇' }
    ],
    summer: [
      { label: '汴梁西瓜酱豆', keyword: '西瓜酱' },
      { label: '开封酱菜小食', keyword: '酱菜' },
      { label: '菊花雪梨茶', keyword: '雪梨' }
    ],
    autumn: [
      { label: '黄河菊韵茶', keyword: '菊花茶' },
      { label: '宋式四味茶点', keyword: '茶点' },
      { label: '开封花生糕', keyword: '花生糕' }
    ]
  }

  return map[season.value]
})

const quote = computed(() =>
    QUOTES[now.getMonth() % QUOTES.length]
)
</script>

<template>
  <section class="season-section">
    <div class="season-grid">
      <blockquote class="quote-block">
        <p class="quote-text">
          {{ quote.text }}
        </p>

        <footer class="quote-foot">
          <span class="quote-source">{{ quote.source }}</span>
          <span class="quote-seal" aria-hidden="true">汴</span>
        </footer>
      </blockquote>

      <div class="season-card">
        <span class="eyebrow">今日节气</span>

        <h3>
          {{ term[0] }}
          <small>{{ now.getMonth() + 1 }}月{{ now.getDate() }}日</small>
        </h3>

        <p class="season-note">
          {{ NOTES[term[0]] || '时令流转，风物各有来处。' }}
        </p>

        <div class="season-picks">
          <RouterLink
              v-for="pick in picks"
              :key="pick.keyword"
              :to="{
                name: 'products',
                query: { keyword: pick.keyword }
              }"
              class="season-chip"
          >
            {{ pick.label }}
          </RouterLink>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.season-section {
  margin: 64px 0;
}

.season-grid {
  display: grid;
  grid-template-columns: 1.15fr 0.85fr;
  gap: 0;
  background: var(--surface-warm);
  border: 1px solid var(--line);
  box-shadow:
      inset 0 0 0 4px var(--surface-strong),
      inset 0 0 0 5px var(--frame, rgba(84, 67, 46, 0.2));
}

.quote-block {
  position: relative;
  margin: 0;
  padding: 40px 44px 32px;
  border-right: 1px solid var(--line);
}

.quote-text {
  margin: 0;
  max-height: 300px;
  color: #4a3f33;
  font-family: var(--kai, "AR PL UKai CN", serif);
  font-size: 19px;
  line-height: 2.05;
  letter-spacing: 0.12em;
  writing-mode: vertical-rl;
  text-orientation: upright;
}

.quote-foot {
  position: absolute;
  right: 26px;
  bottom: 26px;
  display: flex;
  align-items: center;
  gap: 10px;
}

.quote-source {
  color: var(--ink-soft);
  font-size: 11px;
  letter-spacing: 0.1em;
}

.quote-seal {
  width: 26px;
  height: 26px;
  display: grid;
  place-items: center;
  color: #fdf3e3;
  background: #a83226;
  font-family: var(--kai, serif);
  font-size: 14px;
  transform: rotate(-3deg);
}

.season-card {
  padding: 38px 40px;
}

.season-card h3 {
  margin: 0 0 12px;
  font-family: var(--kai, serif);
  font-size: 40px;
  font-weight: 500;
  letter-spacing: 0.08em;
}

.season-card h3 small {
  margin-left: 10px;
  color: var(--ink-soft);
  font-size: 12px;
  letter-spacing: 0.08em;
}

.season-note {
  margin: 0 0 22px;
  color: var(--ink-soft);
  line-height: 1.9;
  font-size: 13px;
}

.season-picks {
  display: flex;
  flex-wrap: wrap;
  gap: 9px;
}

.season-chip {
  padding: 7px 13px;
  color: #6b5f4e;
  background: var(--surface-solid);
  border: 1px solid var(--line);
  border-radius: 999px;
  font-size: 12px;
  text-decoration: none;
  transition: 0.2s ease;
}

.season-chip:hover {
  color: #a83226;
  border-color: rgba(168, 50, 38, 0.45);
}

@media (max-width: 860px) {
  .season-grid {
    grid-template-columns: 1fr;
  }

  .quote-block {
    border-right: 0;
    border-bottom: 1px solid var(--line);
  }

  .quote-text {
    writing-mode: horizontal-tb;
    max-height: none;
    font-size: 16px;
  }
}
</style>
