<!-- 商品详情：大图与购买区、风物记、评价区（评分分布与掌柜回复） -->
<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import request from '../api/request'
import { useAuthStore } from '../stores/auth'
import { toast } from '../utils/dialog'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()

const product = ref(null)
const quantity = ref(1)
const loading = ref(true)
const busy = ref(false)
const favorite = ref(false)

const reviewStats = computed(() => {
  const list = product.value?.reviews || []
  const total = list.length
  const avg = total
      ? list.reduce((sum, item) => sum + Number(item.rating || 0), 0) / total
      : 5

  const dist = [5, 4, 3, 2, 1].map((star) => ({
    star,
    count: list.filter((item) => Number(item.rating) === star).length
  }))

  return { total, avg, dist }
})

function stars(count) {
  const filled = Math.max(0, Math.min(5, Math.round(count)))
  return '★'.repeat(filled) + '☆'.repeat(5 - filled)
}

function formatDate(value) {
  if (!value) {
    return ''
  }

  const date = new Date(value)

  if (Number.isNaN(date.getTime())) {
    return ''
  }

  return `${date.getFullYear()}.${String(date.getMonth() + 1).padStart(2, '0')}.${String(date.getDate()).padStart(2, '0')}`
}

const tagList = computed(() =>
    String(product.value?.tags || '')
        .split(',')
        .filter(Boolean)
)

async function load() {
  loading.value = true

  try {
    product.value = await request.get(
        `/public/products/${route.params.id}`
    )

    if (auth.isLoggedIn && auth.role !== 'ADMIN') {
      favorite.value = await request
          .get(`/user/favorites/${route.params.id}`)
          .catch(() => false)
    }
  } finally {
    loading.value = false
  }
}

function requireTradePermission() {
  if (!auth.isLoggedIn) {
    router.push({
      name: 'auth',
      query: {
        redirect: route.fullPath
      }
    })
    return false
  }

  if (auth.role === 'ADMIN') {
    toast('管理员账号不参与前台交易')
    return false
  }

  return true
}

async function addToCart() {
  if (!requireTradePermission()) {
    return
  }

  busy.value = true

  try {
    await request.post('/user/cart', {
      productId: product.value.id,
      quantity: quantity.value
    })

    toast('已经加入购物篮')
  } catch (error) {
    toast(error.message)
  } finally {
    busy.value = false
  }
}

function buyNow() {
  if (!requireTradePermission()) {
    return
  }

  sessionStorage.setItem(
      'fengwu_checkout',
      JSON.stringify([
        {
          productId: product.value.id,
          name: product.value.name,
          cover: product.value.cover,
          price: product.value.price,
          quantity: quantity.value,
          shopName: product.value.shopName
        }
      ])
  )

  router.push('/checkout')
}

async function toggleFavorite() {
  if (!requireTradePermission()) {
    return
  }

  try {
    if (favorite.value) {
      await request.delete(
          `/user/favorites/${product.value.id}`
      )
      favorite.value = false
    } else {
      await request.post(
          `/user/favorites/${product.value.id}`
      )
      favorite.value = true
    }
  } catch (error) {
    toast(error.message)
  }
}

onMounted(load)
</script>

<template>
  <div v-if="loading" class="container loading-block">
    正在展阅这件风物
  </div>

  <div
      v-else-if="product"
      class="container page-container"
  >
    <nav class="breadcrumb">
      <RouterLink to="/">首页</RouterLink>
      <span>/</span>
      <RouterLink to="/products">风物市集</RouterLink>
      <span>/</span>
      <em>{{ product.name }}</em>
    </nav>

    <section class="detail-grid">
      <div class="detail-image">
        <img :src="product.cover" :alt="product.name" />
        <span>{{ product.origin }}</span>
      </div>

      <div class="detail-info">
        <div class="detail-tags">
          <span v-for="tag in tagList" :key="tag">
            {{ tag }}
          </span>
        </div>

        <h1>{{ product.name }}</h1>
        <p class="subtitle">{{ product.subtitle }}</p>

        <div class="rating-line">
          <strong>★ {{ product.rating }}</strong>
          <span>{{ product.reviewCount }} 条评价</span>
          <span>{{ product.sales }} 人带走</span>
        </div>

        <div class="price-panel">
          <span>风物价</span>
          <strong>
            <small>¥</small>
            {{ Number(product.price).toFixed(2) }}
          </strong>
          <em>课程模拟交易</em>
        </div>

        <div class="fact-grid">
          <div>
            <span>产地</span>
            <strong>{{ product.origin }}</strong>
          </div>
          <div>
            <span>库存</span>
            <strong>{{ product.stock }} 件</strong>
          </div>
          <div>
            <span>店铺</span>
            <strong>{{ product.shopName }}</strong>
          </div>
          <div>
            <span>发货</span>
            <strong>{{ product.shippingNote }}</strong>
          </div>
        </div>

        <div class="purchase-row">
          <div class="quantity">
            <button
                :disabled="quantity <= 1"
                type="button"
                @click="quantity--"
            >
              −
            </button>
            <span>{{ quantity }}</span>
            <button
                :disabled="quantity >= product.stock"
                type="button"
                @click="quantity++"
            >
              ＋
            </button>
          </div>

          <button
              class="outline-button"
              type="button"
              @click="toggleFavorite"
          >
            {{ favorite ? '♥ 已收藏' : '♡ 收藏' }}
          </button>
        </div>

        <div class="purchase-actions">
          <button
              class="outline-button"
              type="button"
              :disabled="busy || product.stock === 0"
              @click="addToCart"
          >
            加入购物篮
          </button>

          <button
              class="ink-button"
              type="button"
              :disabled="product.stock === 0"
              @click="buyNow"
          >
            立即购买
          </button>
        </div>
      </div>
    </section>

    <section class="story-panel">
      <div>
        <span class="eyebrow">风物记</span>
        <h2>一件好物，从何而来</h2>
      </div>

      <div class="story-content">
        <article>
          <h3>产地与文化</h3>
          <p>{{ product.story }}</p>
        </article>

        <article>
          <h3>材料与工艺</h3>
          <p>{{ product.craft }}</p>
        </article>

        <article>
          <h3>包装与发货</h3>
          <p>{{ product.shippingNote }}</p>
        </article>
      </div>
    </section>

    <section class="reviews-section">
      <div class="reviews-head">
        <div>
          <span class="eyebrow">众人说</span>
          <h2>买过的人怎么说</h2>
        </div>

        <div class="score-block">
          <strong class="score">{{ reviewStats.avg.toFixed(1) }}</strong>
          <div>
            <span class="score-stars">{{ stars(Math.round(reviewStats.avg)) }}</span>
            <small>{{ reviewStats.total }} 条真实评价</small>
          </div>
        </div>
      </div>

      <div v-if="reviewStats.total" class="review-summary">
        <div class="rating-bars">
          <div
              v-for="row in reviewStats.dist"
              :key="row.star"
              class="rating-row"
          >
            <span class="star-label">{{ row.star }} 星</span>
            <span class="bar-track">
              <span
                  class="bar-fill"
                  :style="{
                    width: reviewStats.total
                      ? (row.count / reviewStats.total * 100) + '%'
                      : '0%'
                  }"
              ></span>
            </span>
            <span class="bar-count">{{ row.count }}</span>
          </div>
        </div>
      </div>

      <div v-if="product.reviews?.length" class="review-list">
        <article
            v-for="review in product.reviews"
            :key="review.id"
            class="review-item"
        >
          <div class="review-avatar">
            <img
                v-if="review.avatar"
                :src="review.avatar"
                :alt="review.userName"
                loading="lazy"
            />
            <span v-else>{{ review.userName?.slice(0, 1) }}</span>
          </div>

          <div class="review-main">
            <div class="review-head">
              <strong>{{ review.userName }}</strong>
              <span class="review-stars">{{ stars(review.rating) }}</span>
              <time>{{ formatDate(review.createdAt) }}</time>
            </div>

            <p>{{ review.content }}</p>

            <div v-if="review.reply" class="reply">
              <b>掌柜回复</b>
              <span>{{ review.reply }}</span>
            </div>
          </div>
        </article>
      </div>

      <div v-else class="empty-state">
        <h3>还没有评价</h3>
        <p>等待第一位懂它的人。</p>
      </div>
    </section>
  </div>
</template>

<style scoped>
.breadcrumb {
  display: flex;
  flex-wrap: wrap;
  gap: 9px;
  margin-bottom: 24px;
  color: var(--ink-soft);
  font-size: 12px;
}

.detail-grid {
  display: grid;
  grid-template-columns: 1.05fr 0.95fr;
  gap: 58px;
}

.detail-image {
  position: relative;
  aspect-ratio: 1;
  overflow: hidden;
  border: 1px solid var(--line);
  box-shadow: 0 16px 50px rgba(80, 55, 28, 0.1);
}

.detail-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.detail-image > span {
  position: absolute;
  left: 16px;
  bottom: 16px;
  padding: 7px 11px;
  color: #fff8eb;
  background: rgba(37, 38, 31, 0.76);
  font-size: 11px;
}

.detail-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-bottom: 14px;
}

.detail-tags span {
  padding: 4px 9px;
  color: var(--jade);
  background: var(--tint-jade);
  font-size: 11px;
}

.detail-info h1 {
  margin: 0;
  font-family: var(--serif);
  font-size: clamp(34px, 4vw, 52px);
  font-weight: 500;
}

.subtitle {
  margin: 12px 0;
  color: var(--ink-soft);
  font-family: var(--serif);
  font-size: 17px;
}

.rating-line {
  display: flex;
  gap: 18px;
  color: var(--ink-soft);
  font-size: 12px;
}

.rating-line strong {
  color: #b77922;
}

.price-panel {
  display: flex;
  align-items: baseline;
  gap: 14px;
  margin: 22px 0;
  padding: 17px 18px;
  background: var(--surface-sunk);
}

.price-panel > span {
  color: var(--ink-soft);
  font-size: 12px;
}

.price-panel strong {
  color: var(--red);
  font-family: var(--serif);
  font-size: 33px;
  font-weight: 500;
}

.price-panel em {
  margin-left: auto;
  color: var(--ink-soft);
  font-size: 11px;
  font-style: normal;
}

.price-panel small {
  font-family: var(--sans);
  font-size: 13px;
}

.fact-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  border-top: 1px solid var(--line);
  border-left: 1px solid var(--line);
}

.fact-grid div {
  padding: 12px 13px;
  border-right: 1px solid var(--line);
  border-bottom: 1px solid var(--line);
}

.fact-grid span,
.fact-grid strong {
  display: block;
}

.fact-grid span {
  color: var(--ink-soft);
  font-size: 10px;
}

.fact-grid strong {
  margin-top: 5px;
  font-family: var(--serif);
  font-size: 13px;
  font-weight: 500;
}

.purchase-row {
  display: flex;
  gap: 10px;
  margin-top: 22px;
}

.quantity {
  display: flex;
  align-items: center;
  border: 1px solid var(--line);
}

.quantity button {
  width: 38px;
  height: 40px;
  border: 0;
  background: transparent;
  cursor: pointer;
}

.quantity span {
  width: 34px;
  text-align: center;
}

.purchase-row > .outline-button {
  flex: 1;
}

.purchase-actions {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 10px;
  margin-top: 11px;
}

.story-panel {
  display: grid;
  grid-template-columns: 0.35fr 1fr;
  gap: 54px;
  margin-top: 76px;
  padding: 54px;
  color: #ede2cf;
  background: #29362f;
}

.story-panel h2 {
  margin: 0;
  font-family: var(--serif);
  font-size: 35px;
  font-weight: 400;
  line-height: 1.5;
}

.story-panel .eyebrow {
  color: #d8ad70;
}

.story-content {
  display: grid;
  gap: 28px;
}

.story-content article {
  padding-bottom: 22px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.story-content h3 {
  margin: 0 0 10px;
  font-family: var(--serif);
  font-size: 19px;
}

.story-content p {
  margin: 0;
  color: #bec5bd;
  font-family: var(--serif);
  line-height: 2;
}

.reviews-section {
  max-width: 920px;
  margin: 54px auto 0;
}

.reviews-head {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  justify-content: space-between;
  gap: 16px;
  padding-bottom: 18px;
  border-bottom: 1px solid var(--line);
}

.score-block {
  display: flex;
  align-items: center;
  gap: 14px;
}

.score {
  color: var(--red);
  font-family: var(--serif);
  font-size: 44px;
  font-weight: 400;
  line-height: 1;
}

.score-block small {
  display: block;
  margin-top: 4px;
  color: var(--ink-soft);
  font-size: 11px;
}

.score-stars {
  color: #c98a2e;
  font-size: 13px;
  letter-spacing: 2px;
}

.review-summary {
  padding: 18px 0 6px;
}

.rating-bars {
  display: grid;
  gap: 7px;
  max-width: 460px;
}

.rating-row {
  display: grid;
  grid-template-columns: 40px 1fr 28px;
  align-items: center;
  gap: 10px;
  font-size: 11px;
  color: var(--ink-soft);
}

.bar-track {
  height: 6px;
  overflow: hidden;
  background: var(--surface-sunk);
  border-radius: 999px;
}

.bar-fill {
  display: block;
  height: 100%;
  background: linear-gradient(90deg, #d8a94e, #c98a2e);
  border-radius: 999px;
  transition: width 0.4s ease;
}

.bar-count {
  text-align: right;
}

.review-list {
  border-top: 1px solid var(--line);
}

.review-item {
  display: grid;
  grid-template-columns: 42px 1fr;
  gap: 14px;
  padding: 22px 0;
  border-bottom: 1px solid var(--line);
}

.review-avatar {
  width: 42px;
  height: 42px;
  overflow: hidden;
  display: grid;
  place-items: center;
  color: var(--jade);
  background: var(--tint-jade);
  border-radius: 50%;
  font-family: var(--serif);
}

.review-avatar img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.review-main {
  min-width: 0;
}

.review-head {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 10px;
}

.review-head time {
  margin-left: auto;
  color: #a2978a;
  font-size: 11px;
}

.review-head .review-stars {
  color: #c98a2e;
  font-size: 11px;
  letter-spacing: 1px;
}

.review-item p {
  margin: 8px 0 0;
  line-height: 1.85;
}

.reply {
  position: relative;
  margin-top: 12px;
  padding: 12px 14px;
  background: var(--tint-warm);
  border-left: 2px solid rgba(159, 45, 34, 0.35);
  font-size: 12px;
  line-height: 1.8;
}

.reply b {
  display: block;
  margin-bottom: 3px;
  color: var(--red);
  font-size: 11px;
  letter-spacing: 0.08em;
}

@media (max-width: 900px) {
  .detail-grid,
  .story-panel {
    grid-template-columns: 1fr;
    gap: 30px;
  }

  .story-panel {
    padding: 34px;
  }
}

@media (max-width: 600px) {
  .purchase-actions {
    grid-template-columns: 1fr;
  }

  .story-panel {
    margin-top: 48px;
    padding: 26px 20px;
  }
}
</style>