<!-- 汴河手绘地图（纯 SVG）：七处地标可点，按产地跳转筛选 -->
<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()
const active = ref('')

const landmarks = [
  {
    id: 'longting',
    name: '龙亭',
    note: '官瓷 · 汴绣',
    icon: 'sym-longting',
    x: 380,
    y: 196,
    keyword: '龙亭区'
  },
  {
    id: 'tieta',
    name: '铁塔',
    note: '宋韵文创',
    icon: 'sym-pagoda',
    x: 726,
    y: 186,
    keyword: '顺河'
  },
  {
    id: 'xiangguo',
    name: '大相国寺',
    note: '香囊 · 手作',
    icon: 'sym-temple',
    x: 610,
    y: 216,
    keyword: '鼓楼区'
  },
  {
    id: 'zhouqiao',
    name: '州桥',
    note: '夜市 · 团扇',
    icon: 'sym-bridge',
    x: 468,
    y: 312,
    keyword: '州桥'
  },
  {
    id: 'shudianjie',
    name: '书店街',
    note: '茶点 · 茶器',
    icon: 'sym-street',
    x: 648,
    y: 366,
    keyword: '书店街'
  },
  {
    id: 'zhuxian',
    name: '朱仙镇',
    note: '木版年画 · 剪纸',
    icon: 'sym-town',
    x: 848,
    y: 448,
    keyword: '朱仙镇'
  },
  {
    id: 'juhua',
    name: '菊花田',
    note: '菊花茶 · 时令',
    icon: 'sym-flower',
    x: 146,
    y: 388,
    keyword: '城乡一体化示范区'
  }
]

function go(item) {
  router.push({
    name: 'products',
    query: { keyword: item.keyword }
  })
}
</script>

<template>
  <section class="map-section">
    <div class="section-title">
      <div>
        <span class="eyebrow">汴河两岸</span>
        <h2>点一点地标，寻那一片的风物</h2>
      </div>

      <p>从龙亭到朱仙镇，八朝古都的手艺各有来处。</p>
    </div>

    <div class="map-wrap">
      <svg
          class="city-map"
          viewBox="0 0 1100 520"
          role="img"
          aria-label="开封风物地图"
      >
        <defs>
          <linearGradient id="riverGrad" x1="0" y1="0" x2="1" y2="0">
            <stop offset="0%" stop-color="#8aa9a2" stop-opacity="0.55" />
            <stop offset="50%" stop-color="#6f9188" stop-opacity="0.75" />
            <stop offset="100%" stop-color="#8aa9a2" stop-opacity="0.55" />
          </linearGradient>

          <pattern
              id="fieldLines"
              width="10"
              height="10"
              patternUnits="userSpaceOnUse"
              patternTransform="rotate(35)"
          >
            <line x1="0" y1="0" x2="0" y2="10"
                  stroke="#b9a77e" stroke-width="0.8" opacity="0.5" />
          </pattern>

          <!-- 龙亭：重檐殿宇 -->
          <symbol id="sym-longting" viewBox="0 0 40 40">
            <g fill="none" stroke="currentColor" stroke-width="1.6"
               stroke-linecap="round" stroke-linejoin="round">
              <path d="M8 20 L20 13 L32 20 Z" />
              <path d="M11 20 L11 15 M29 20 L29 15" opacity="0.7" />
              <path d="M12 20 L12 27 L28 27 L28 20" />
              <path d="M16 27 L16 32 M24 27 L24 32" opacity="0.8" />
              <path d="M7 32 L33 32" />
            </g>
          </symbol>

          <!-- 铁塔：十三层 -->
          <symbol id="sym-pagoda" viewBox="0 0 40 40">
            <g fill="none" stroke="currentColor" stroke-width="1.5"
               stroke-linecap="round" stroke-linejoin="round">
              <path d="M20 5 L20 9" />
              <path d="M15 11 L25 11 M14 16 L26 16 M13 22 L27 22 M12 29 L28 29" />
              <path d="M17 11 L17 33 M23 11 L23 33" />
              <path d="M11 33 L29 33" />
            </g>
          </symbol>

          <!-- 大相国寺：歇山顶 -->
          <symbol id="sym-temple" viewBox="0 0 40 40">
            <g fill="none" stroke="currentColor" stroke-width="1.6"
               stroke-linecap="round" stroke-linejoin="round">
              <path d="M6 19 C13 15 27 15 34 19" />
              <path d="M6 19 L10 15 M34 19 L30 15" />
              <path d="M11 19 L11 26 M29 19 L29 26" />
              <path d="M9 26 L31 26" />
              <path d="M15 26 L15 32 M25 26 L25 32" />
              <path d="M7 32 L33 32" />
            </g>
          </symbol>

          <!-- 州桥：拱桥 -->
          <symbol id="sym-bridge" viewBox="0 0 40 40">
            <g fill="none" stroke="currentColor" stroke-width="1.6"
               stroke-linecap="round">
              <path d="M5 27 C11 27 12 15 20 15 C28 15 29 27 35 27" />
              <path d="M5 30 L35 30" opacity="0.8" />
              <path d="M12 30 C14 24 17 22 20 22" opacity="0.7" />
              <path d="M28 30 C26 24 23 22 20 22" opacity="0.7" />
            </g>
          </symbol>

          <!-- 书店街：街门 -->
          <symbol id="sym-street" viewBox="0 0 40 40">
            <g fill="none" stroke="currentColor" stroke-width="1.5"
               stroke-linecap="round" stroke-linejoin="round">
              <path d="M9 13 L31 13" />
              <path d="M12 13 L12 32 M28 13 L28 32" />
              <path d="M16 32 L16 22 L24 22 L24 32" />
              <path d="M20 17 L20 20" opacity="0.8" />
            </g>
          </symbol>

          <!-- 朱仙镇：屋舍连绵 -->
          <symbol id="sym-town" viewBox="0 0 40 40">
            <g fill="none" stroke="currentColor" stroke-width="1.5"
               stroke-linecap="round" stroke-linejoin="round">
              <path d="M4 24 L12 18 L20 24 Z" />
              <path d="M8 24 L8 31 L16 31 L16 24" />
              <path d="M18 26 L26 20 L34 26 Z" />
              <path d="M22 26 L22 32 L30 32 L30 26" />
            </g>
          </symbol>

          <!-- 菊花 -->
          <symbol id="sym-flower" viewBox="0 0 40 40">
            <g fill="none" stroke="currentColor" stroke-width="1.4"
               stroke-linecap="round">
              <circle cx="20" cy="18" r="3" />
              <path d="M20 4 L20 12 M20 24 L20 32 M8 18 L14 18 M26 18 L32 18" />
              <path d="M11 9 L15 13 M29 9 L25 13 M11 27 L15 23 M29 27 L25 23" opacity="0.8" />
            </g>
          </symbol>
        </defs>

        <!-- 纸底 -->
        <rect x="0" y="0" width="1100" height="520" fill="#f7eedd" opacity="0.72" />

        <!-- 黄河 -->
        <path
            d="M-20 96 C120 62 200 118 320 92 C440 66 520 112 640 88
               C760 64 860 104 1120 74"
            fill="none"
            stroke="url(#riverGrad)"
            stroke-width="26"
            stroke-linecap="round"
            opacity="0.75"
        />
        <path
            d="M-20 96 C120 62 200 118 320 92 C440 66 520 112 640 88
               C760 64 860 104 1120 74"
            fill="none"
            stroke="#5c7f78"
            stroke-width="1"
            stroke-dasharray="7 9"
            opacity="0.5"
        />
        <text x="66" y="70" class="map-water-label">黄 河</text>

        <!-- 菊花田 -->
        <g opacity="0.5">
          <path
              d="M64 356 C118 336 176 340 214 366 C238 384 224 424 190 438
                 C144 456 84 444 62 414 Z"
              fill="url(#fieldLines)"
              stroke="#b7a67d"
              stroke-width="1"
              stroke-dasharray="4 5"
          />
        </g>

        <!-- 城墙 -->
        <rect
            x="268" y="150" width="546" height="292" rx="26"
            fill="none" stroke="#8a7656" stroke-width="2.2"
            stroke-dasharray="1 0" opacity="0.55"
        />
        <rect
            x="276" y="158" width="530" height="276" rx="20"
            fill="none" stroke="#8a7656" stroke-width="1"
            stroke-dasharray="5 7" opacity="0.4"
        />

        <!-- 城门 -->
        <g fill="#f7eedd" stroke="#8a7656" stroke-width="1.5" opacity="0.9">
          <rect x="264" y="268" width="8" height="30" rx="1" />
          <rect x="810" y="296" width="8" height="30" rx="1" />
          <rect x="506" y="438" width="32" height="8" rx="1" />
          <rect x="470" y="144" width="32" height="8" rx="1" />
        </g>

        <!-- 汴河 -->
        <path
            d="M20 318 C120 306 200 340 300 330 C400 320 420 292 520 300
               C620 308 700 344 800 336 C900 328 980 300 1080 312"
            fill="none"
            stroke="url(#riverGrad)"
            stroke-width="15"
            stroke-linecap="round"
        />
        <path
            d="M20 318 C120 306 200 340 300 330 C400 320 420 292 520 300
               C620 308 700 344 800 336 C900 328 980 300 1080 312"
            fill="none"
            stroke="#ffffff"
            stroke-width="1.1"
            stroke-dasharray="3 8"
            opacity="0.55"
        />
        <text x="948" y="292" class="map-water-label">汴 河</text>

        <!-- 街巷 -->
        <g
            fill="none"
            stroke="#a6926c"
            stroke-width="1.2"
            stroke-dasharray="6 6"
            opacity="0.55"
        >
          <path d="M300 210 L470 210 L470 250" />
          <path d="M540 286 L700 286 L700 330" />
          <path d="M300 380 L430 380 L430 330" />
          <path d="M600 300 L600 400 L820 400" />
          <path d="M520 360 L520 440" />
        </g>

        <!-- 城名 -->
        <text x="356" y="424" class="city-name">开 封 城</text>

        <!-- 舟与柳：汴河两岸的日常 -->
        <g
            fill="none"
            stroke="#8a7656"
            stroke-width="1.4"
            stroke-linecap="round"
            opacity="0.75"
        >
          <g transform="translate(300 316)">
            <path d="M-16 6 C-10 12 10 12 16 6" />
            <path d="M-12 6 L12 6" />
            <path d="M0 6 L0 -6 L10 -2 L0 2" fill="#f7eedd" />
          </g>
          <g transform="translate(792 340)">
            <path d="M-14 5 C-8 10 8 10 14 5" />
            <path d="M0 5 L0 -5 L9 -2 L0 1" fill="#f7eedd" />
          </g>
          <g transform="translate(238 356)" opacity="0.8">
            <path d="M0 26 L0 4" />
            <path d="M0 6 C-8 2 -12 -4 -12 -10" />
            <path d="M0 10 C9 5 13 -2 12 -9" />
            <path d="M0 15 C-9 12 -14 7 -15 1" />
            <path d="M0 -2 L-4 -8 M0 -2 L4 -7" />
          </g>
          <g transform="translate(884 306)" opacity="0.7">
            <path d="M0 26 L0 6" />
            <path d="M0 8 C-8 4 -11 -2 -11 -8" />
            <path d="M0 12 C8 7 11 0 10 -6" />
          </g>
        </g>

        <!-- 地标 -->
        <g
            v-for="item in landmarks"
            :key="item.id"
            class="landmark"
            :class="{ active: active === item.id }"
            :transform="`translate(${item.x} ${item.y})`"
            role="button"
            tabindex="0"
            :aria-label="`查看${item.name}一带的风物`"
            @click="go(item)"
            @keydown.enter="go(item)"
            @mouseenter="active = item.id"
            @mouseleave="active = ''"
            @focus="active = item.id"
            @blur="active = ''"
        >
          <circle class="halo" cx="0" cy="0" r="26" />
          <circle class="dot" cx="0" cy="0" r="20" />

          <g class="icon" transform="translate(-20 -20)">
            <use :href="`#${item.icon}`" width="40" height="40" />
          </g>

          <text class="label" x="0" y="42" text-anchor="middle">
            {{ item.name }}
          </text>
          <text class="note" x="0" y="58" text-anchor="middle">
            {{ item.note }}
          </text>
        </g>

        <!-- 落款印 -->
        <g transform="translate(1016 446) rotate(-4)" opacity="0.9">
          <rect x="0" y="0" width="52" height="52" rx="3"
                fill="#a83226" opacity="0.9" />
          <rect x="5" y="5" width="42" height="42"
                fill="none" stroke="#fdf3e3" stroke-width="1.2" />
          <text x="26" y="36" text-anchor="middle"
                font-size="24" fill="#fdf3e3"
                font-family="'AR PL UKai CN', serif">汴</text>
        </g>
      </svg>
    </div>
  </section>
</template>

<style scoped>
.map-section {
  margin-top: 64px;
}

.map-wrap {
  padding: 12px;
  background: var(--surface-warm);
  border: 1px solid rgba(84, 67, 46, 0.2);
  box-shadow:
      inset 0 0 0 4px var(--surface-strong),
      inset 0 0 0 5px rgba(84, 67, 46, 0.16),
      0 20px 50px rgba(80, 55, 28, 0.08);
}

.city-map {
  width: 100%;
  height: auto;
  display: block;
  color: #7c6748;
}

.city-name {
  fill: rgba(124, 103, 72, 0.45);
  font-family: var(--kai, "AR PL UKai CN", serif);
  font-size: 17px;
  letter-spacing: 0.55em;
}

.map-water-label {
  fill: #5d7f79;
  font-family: var(--kai, "AR PL UKai CN", serif);
  font-size: 15px;
  letter-spacing: 0.4em;
  opacity: 0.85;
}

.landmark {
  cursor: pointer;
  color: #7c6748;
  transition: color 0.2s ease;
}

.landmark .dot {
  fill: rgba(255, 253, 248, 0.86);
  stroke: rgba(124, 103, 72, 0.45);
  stroke-width: 1.2;
  transition: 0.22s ease;
}

.landmark .halo {
  fill: rgba(168, 50, 38, 0);
  transition: 0.22s ease;
}

.landmark .icon {
  color: inherit;
}

.landmark .label {
  font-family: var(--kai, "AR PL UKai CN", serif);
  font-size: 16px;
  fill: currentColor;
  letter-spacing: 0.08em;
}

.landmark .note {
  font-size: 10px;
  fill: #9a8a70;
  letter-spacing: 0.05em;
  opacity: 0;
  transition: opacity 0.2s ease;
}

.landmark:hover,
.landmark:focus-visible,
.landmark.active {
  color: #a83226;
  outline: none;
}

.landmark:hover .dot,
.landmark.active .dot {
  fill: #fffaf0;
  stroke: rgba(168, 50, 38, 0.75);
  stroke-width: 1.6;
}

.landmark:hover .halo,
.landmark.active .halo {
  fill: rgba(168, 50, 38, 0.1);
}

.landmark:hover .note,
.landmark.active .note {
  opacity: 1;
  fill: #a8785a;
}

@media (max-width: 760px) {
  .map-wrap {
    padding: 6px;
  }

  .landmark .label {
    font-size: 19px;
  }

  .landmark .note {
    display: none;
  }
}
</style>
