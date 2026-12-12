<!-- 商品卡：封面、产地标签与小印、非遗角标、评分、标签、价格与快捷加购 -->
<script setup>
import { computed, ref } from 'vue'
import { useRouter } from 'vue-router'
import request from '../api/request'
import { useAuthStore } from '../stores/auth'
import { categoryColor } from '../utils/palette'
import { toast } from '../utils/dialog'

const props = defineProps({
  product: {
    type: Object,
    required: true
  }
})

const router = useRouter()
const auth = useAuthStore()
const loading = ref(false)

const allTags = computed(() =>
    String(props.product.tags || '')
        .split(',')
        .filter(Boolean)
)

const tags = computed(() => allTags.value.slice(0, 2))

const isHeritage = computed(() =>
    allTags.value.some((tag) => tag.includes('非遗'))
)

const catColor = computed(() =>
    categoryColor(props.product.categoryName)
)

const SEAL_ALIAS = [
  ['朱仙', '朱仙'],
  ['龙亭', '龙亭'],
  ['鼓楼', '鼓楼'],
  ['书店', '书店'],
  ['顺河', '顺河'],
  ['城乡', '汴梁']
]

const originSeal = computed(() => {
  const raw = String(props.product.origin || '开封')

  for (const [key, seal] of SEAL_ALIAS) {
    if (raw.includes(key)) {
      return seal
    }
  }

  return '汴梁'
})

const ratingText = computed(() =>
    Number(props.product.rating || 5).toFixed(1)
)

function openDetail() {
  router.push(`/products/${props.product.id}`)
}

async function addToCart() {
  if (!auth.isLoggedIn) {
    router.push({
      name: 'auth',
      query: {
        redirect: `/products/${props.product.id}`
      }
    })
    return
  }

  if (auth.role === 'ADMIN') {
    toast('管理员账号不参与前台交易')
    return
  }

  loading.value = true

  try {
    await request.post('/user/cart', {
      productId: props.product.id,
      quantity: 1
    })
  } catch (error) {
    toast(error.message)
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <article class="product-card" @click="openDetail">
    <div class="product-image">
      <img
          :src="product.cover"
          :alt="product.name"
          loading="lazy"
      />

      <span class="origin-label">
        {{ product.origin || '开封特产' }}
      </span>

      <span v-if="isHeritage" class="heritage-badge">
        非遗
      </span>

      <span class="origin-seal" aria-hidden="true">
        {{ originSeal }}
      </span>

      <button
          class="quick-add"
          type="button"
          :disabled="loading"
          @click.stop="addToCart"
      >
        {{ loading ? '加入中' : '＋ 加入购物篮' }}
      </button>
    </div>

    <div class="product-body">
      <div class="product-meta">
        <span class="category">{{ product.categoryName || '开封风物' }}</span>

        <span class="rating">
          <b>★</b>
          {{ ratingText }}
          <em>({{ product.reviewCount || 0 }})</em>
        </span>
      </div>

      <h3>{{ product.name }}</h3>
      <p>{{ product.subtitle }}</p>

      <div v-if="tags.length" class="tag-row">
        <span
            v-for="tag in tags"
            :key="tag"
            :style="{
              color: catColor.ink,
              background: catColor.soft
            }"
        >
          {{ tag }}
        </span>
      </div>

      <div class="product-bottom">
        <strong>
          <small>¥</small>
          {{ Number(product.price).toFixed(2) }}
        </strong>

        <span class="sales">{{ product.sales || 0 }} 人带走</span>
      </div>
    </div>
  </article>
</template>

<style scoped>
.product-card {
  overflow: hidden;
  min-width: 0;
  background: var(--surface);
  border: 1px solid var(--line);
  cursor: pointer;
  transition: 0.25s ease;
}

.product-card:hover {
  transform: translateY(-5px);
  border-color: rgba(159, 45, 34, 0.28);
  box-shadow: 0 16px 45px rgba(80, 55, 28, 0.12);
}

.product-image {
  position: relative;
  overflow: hidden;
  aspect-ratio: 1 / 0.9;
  background: var(--paper-deep);
}

.product-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.45s ease;
}

.product-card:hover .product-image img {
  transform: scale(1.035);
}

.origin-seal {
  position: absolute;
  left: 12px;
  bottom: 12px;
  width: 32px;
  height: 32px;
  display: grid;
  place-items: center;
  color: #fdf3e3;
  background: rgba(168, 50, 38, 0.92);
  border: 1px solid rgba(253, 243, 227, 0.55);
  font-family: var(--kai, "AR PL UKai CN", serif);
  font-size: 12px;
  line-height: 1.05;
  letter-spacing: 0.02em;
  text-align: center;
  transform: rotate(-3deg);
  box-shadow: 0 3px 8px rgba(90, 24, 18, 0.25);
  writing-mode: vertical-rl;
  padding: 2px;
}

.heritage-badge {
  position: absolute;
  top: 12px;
  right: 12px;
  padding: 4px 8px;
  color: #7d2119;
  background: rgba(250, 240, 220, 0.92);
  border: 1px solid rgba(159, 45, 34, 0.45);
  font-family: var(--serif);
  font-size: 10px;
  letter-spacing: 0.16em;
  backdrop-filter: blur(4px);
}

.origin-label {
  position: absolute;
  top: 12px;
  left: 12px;
  padding: 5px 9px;
  color: #fff8ec;
  background: rgba(39, 35, 30, 0.78);
  font-size: 10px;
  backdrop-filter: blur(5px);
}

.quick-add {
  position: absolute;
  right: 12px;
  bottom: 12px;
  padding: 8px 12px;
  color: #fff8ed;
  background: var(--red);
  border: 0;
  cursor: pointer;
  opacity: 0;
  transform: translateY(7px);
  transition: 0.2s ease;
}

.product-card:hover .quick-add,
.quick-add:focus-visible {
  opacity: 1;
  transform: translateY(0);
}

.product-body {
  padding: 17px;
}

.product-meta {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  color: var(--ink-soft);
  font-size: 10px;
}

.product-meta .category {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  letter-spacing: 0.06em;
}

.product-meta .rating {
  display: inline-flex;
  align-items: center;
  gap: 3px;
  flex-shrink: 0;
  color: #9a6a2c;
}

.product-meta .rating b {
  color: #c98a2e;
  font-size: 11px;
}

.product-meta .rating em {
  color: var(--ink-soft);
  font-style: normal;
}

.product-card h3 {
  margin: 9px 0 5px;
  font-family: var(--serif);
  font-size: 18px;
}

.product-card p {
  margin: 0;
  overflow: hidden;
  color: var(--ink-soft);
  font-size: 12px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.tag-row {
  display: flex;
  gap: 6px;
  margin-top: 11px;
}

.tag-row span {
  padding: 3px 8px;
  border-radius: 20px;
  font-size: 10px;
  border: 1px solid color-mix(in srgb, currentColor 22%, transparent);
}

.product-bottom {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 10px;
  margin-top: 15px;
  padding-top: 13px;
  border-top: 1px solid var(--line);
}

.product-bottom strong {
  color: var(--red);
  font-family: var(--serif);
  font-size: 19px;
}

.product-bottom small {
  font-family: var(--sans);
  font-size: 11px;
}

.product-bottom span {
  color: var(--ink-soft);
  font-size: 10px;
}

@media (max-width: 720px) {
  .quick-add {
    padding: 6px 8px;
    opacity: 1;
    transform: none;
    font-size: 10px;
  }

  .product-body {
    padding: 12px;
  }

  .product-card h3 {
    font-size: 15px;
  }

  .tag-row {
    display: none;
  }
}
</style>