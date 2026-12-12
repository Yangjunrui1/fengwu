<!-- 首页：Hero、分类入口、汴河地图、节气、精选商品与品牌故事 -->
<script setup>
import { onMounted, ref } from 'vue'
import request from '../api/request'
import ProductCard from '../components/ProductCard.vue'
import CityMap from '../components/CityMap.vue'
import { categoryColor } from '../utils/palette'
import SeasonQuote from '../components/SeasonQuote.vue'

const categories = ref([])
const banners = ref([])
const products = ref([])
const overview = ref({
  products: 0,
  shops: 0,
  reviews: 0
})
const loading = ref(true)

onMounted(async () => {
  try {
    const [
      categoryData,
      bannerData,
      productData,
      overviewData
    ] = await Promise.all([
      request.get('/public/categories'),
      request.get('/public/banners'),
      request.get('/public/products', {
        params: {
          page: 1,
          size: 8
        }
      }),
      request.get('/public/overview')
    ])

    categories.value = categoryData
    banners.value = bannerData
    products.value = productData.records
    overview.value = overviewData
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <div>
    <section class="hero">
      <div class="container hero-grid">
        <div class="hero-copy">
          <span class="eyebrow">一城宋韵 · 半城烟火</span>

          <h1>
            不止是一份特产，<br />
            <em>更是一段汴梁。</em>
          </h1>

          <p>
            循着一针一线的汴绣、一刀一版的年画、
            一盏清润的菊花茶，发现开封手艺人认真生活的证据。
          </p>

          <div class="hero-actions">
            <RouterLink
                to="/products"
                class="ink-button"
            >
              去逛风物市集
            </RouterLink>

            <RouterLink
                to="/auth"
                class="outline-button"
            >
              登录后下单
            </RouterLink>
          </div>

          <div class="hero-stats">
            <div>
              <strong>{{ overview.products }}</strong>
              <span>在售风物</span>
            </div>
            <div>
              <strong>{{ overview.shops }}</strong>
              <span>特色店铺</span>
            </div>
            <div>
              <strong>{{ overview.reviews }}</strong>
              <span>用户评价</span>
            </div>
          </div>
        </div>

        <div class="hero-visual">
          <img
              :src="
              banners[0]?.image ||
              '/assets/photos/products/3-woodblock-print.jpg'
            "
              alt="开封风物市集"
          />

          <div class="hero-caption">
            <span>本期风物</span>
            <strong>
              {{ banners[0]?.title || '一城宋韵，半城烟火' }}
            </strong>
            <p>{{ banners[0]?.subtitle }}</p>
          </div>
        </div>
      </div>
    </section>

    <section class="container category-section">
      <div class="section-title">
        <div>
          <span class="eyebrow">寻物有径</span>
          <h2>按一份心意，寻一件好物</h2>
        </div>

        <RouterLink
            to="/products"
            class="section-link"
        >
          查看全部
        </RouterLink>
      </div>

      <div class="category-grid">
        <RouterLink
            v-for="category in categories"
            :key="category.id"
            :to="{
            name: 'products',
            query: {
              categoryId: category.id
            }
          }"
            class="category-card"
            :style="{
              '--cat-ink': categoryColor(category.name).ink,
              '--cat-soft': categoryColor(category.name).soft
            }"
        >
          <span class="category-icon">
            {{ category.icon }}
          </span>

          <div>
            <strong>{{ category.name }}</strong>
            <p>{{ category.description }}</p>
          </div>
        </RouterLink>
      </div>
    </section>

    <div class="container">
      <div class="book-rule"><span>汴 河 两 岸</span></div>
    </div>

    <div class="container">
      <CityMap />
    </div>

    <div class="container">
      <div class="book-rule"><span>今 日 精 选</span></div>
    </div>

    <section class="container">
      <div class="section-title">
        <div>
          <span class="eyebrow">今日精选</span>
          <h2>被大家带走的开封</h2>
        </div>

        <p>
          从非遗针脚到市井甜香，每一件都来自具体的店铺、
          手艺与产地。
        </p>
      </div>

      <div v-if="loading" class="loading-block">
        正在展开风物卷轴
      </div>

      <div v-else class="product-grid">
        <ProductCard
            v-for="product in products"
            :key="product.id"
            :product="product"
        />
      </div>

      <div class="more-action">
        <RouterLink
            to="/products"
            class="outline-button"
        >
          更多风物，慢慢逛
        </RouterLink>
      </div>
    </section>

    <div class="container">
      <SeasonQuote />
    </div>

    <section class="story">
      <div class="container story-grid">
        <div>
          <span class="eyebrow">手艺有温度</span>
          <h2>让传统手艺，<br />在当下继续被使用。</h2>
        </div>

        <div>
          <p>
            我们不仅展示商品，也记录产地、工艺与文化。
            让你知道它从谁手中出发，又如何来到生活里。
          </p>

          <div class="story-points">
            <div>
              <b>壹</b>
              <span>产地直连本地店铺与手艺人</span>
            </div>
            <div>
              <b>贰</b>
              <span>工艺说明可读、可追溯</span>
            </div>
            <div>
              <b>叁</b>
              <span>订单和评价形成完整交易闭环</span>
            </div>
          </div>
        </div>
      </div>
    </section>
  </div>
</template>

<style scoped>
.hero {
  padding: 68px 0 76px;
  background:
      linear-gradient(
          110deg,
          rgba(248, 242, 231, 0.98),
          rgba(239, 228, 209, 0.6)
      ),
      repeating-linear-gradient(
          90deg,
          transparent 0 80px,
          rgba(91, 70, 40, 0.04) 80px 81px
      );
  border-bottom: 1px solid var(--line);
}

.hero-grid {
  display: grid;
  grid-template-columns: 1fr 1.02fr;
  align-items: center;
  gap: 64px;
}

.hero-copy h1 {
  margin: 0;
  font-family: var(--serif);
  font-size: clamp(34px, 3.9vw, 56px);
  font-weight: 500;
  line-height: 1.32;
  letter-spacing: 0.02em;
  text-wrap: balance;
}

.hero-copy h1 em {
  color: var(--red);
  font-style: normal;
}

.hero-copy > p {
  max-width: 520px;
  margin: 24px 0 30px;
  color: var(--ink-soft);
  font-family: var(--serif);
  font-size: 17px;
  line-height: 2;
}

.hero-actions {
  display: flex;
  gap: 12px;
}

.hero-stats {
  display: flex;
  gap: 34px;
  margin-top: 42px;
}

.hero-stats div {
  display: grid;
  gap: 3px;
}

.hero-stats strong {
  font-family: var(--serif);
  font-size: 25px;
  font-weight: 500;
}

.hero-stats span {
  color: var(--ink-soft);
  font-size: 11px;
}

.hero-visual {
  position: relative;
  padding: 12px;
  background: var(--paper-light);
  box-shadow: 0 26px 70px rgba(82, 53, 23, 0.18);
  transform: rotate(1deg);
}

.hero-visual img {
  width: 100%;
  aspect-ratio: 1.08;
  object-fit: cover;
}

.hero-caption {
  padding: 18px 20px 20px;
}

.hero-caption span {
  color: var(--red);
  font-size: 10px;
  font-weight: 700;
  letter-spacing: 0.14em;
}

.hero-caption strong {
  display: block;
  margin: 6px 0;
  font-family: var(--serif);
  font-size: 21px;
}

.hero-caption p {
  margin: 0;
  color: var(--ink-soft);
  font-size: 12px;
}

.category-section {
  padding-top: 58px;
}

.category-grid {
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  border: 1px solid var(--line);
}

.category-card {
  min-height: 160px;
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 24px 20px;
  border-right: 1px solid var(--line);
  background: var(--surface-soft);
  text-decoration: none;
  transition: 0.22s ease;
}

.category-card:last-child {
  border-right: 0;
}

.category-card:hover {
  border-color: color-mix(in srgb, var(--cat-ink, var(--red)) 45%, transparent);
  background: var(--surface-strong);
  transform: translateY(-2px);
}

.category-icon {
  width: 46px;
  height: 46px;
  display: grid;
  place-items: center;
  flex-shrink: 0;
  color: var(--cat-ink, var(--red));
  background: var(--cat-soft, #f5dfd8);
  border: 1px solid color-mix(in srgb, var(--cat-ink, var(--red)) 32%, transparent);
  border-radius: 50%;
  font-family: var(--kai, var(--serif));
  font-size: 20px;
}

.category-card strong {
  font-family: var(--serif);
  font-size: 16px;
}

.category-card p {
  margin: 6px 0 0;
  color: var(--ink-soft);
  font-size: 11px;
  line-height: 1.6;
}

.more-action {
  display: flex;
  justify-content: center;
  margin-top: 34px;
}

.story {
  margin-top: 82px;
  padding: 76px 0;
  color: #ede2cf;
  background: #29362f;
}

.story-grid {
  display: grid;
  grid-template-columns: 0.85fr 1.15fr;
  gap: 80px;
}

.story .eyebrow {
  color: #d8ad70;
}

.story h2 {
  margin: 0;
  font-family: var(--serif);
  font-size: clamp(34px, 4vw, 54px);
  font-weight: 500;
  line-height: 1.45;
}

.story p {
  margin-top: 0;
  color: #b9c2ba;
  line-height: 2;
}

.story-points {
  margin-top: 28px;
  border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.story-points div {
  display: flex;
  gap: 16px;
  padding: 16px 0;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.story-points b {
  color: #d7ad71;
  font-family: var(--serif);
}

@media (max-width: 900px) {
  .hero-grid,
  .story-grid {
    grid-template-columns: 1fr;
    gap: 40px;
  }

  .category-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .category-card {
    border-bottom: 1px solid var(--line);
  }
}

@media (max-width: 600px) {
  .hero {
    padding: 42px 0 52px;
  }

  .hero-copy h1 {
    font-size: 42px;
  }

  .hero-visual {
    transform: none;
  }

  .category-grid {
    grid-template-columns: 1fr;
  }

  .category-card {
    border-right: 0;
  }
}
</style>