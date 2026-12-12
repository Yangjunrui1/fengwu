<!-- 风物市集：关键词/分类/排序筛选、筛选条件、骨架屏与分页 -->
<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import request from '../api/request'
import ProductCard from '../components/ProductCard.vue'

const route = useRoute()
const router = useRouter()

const categories = ref([])
const products = ref([])
const total = ref(0)
const loading = ref(true)

const SORT_OPTIONS = [
  { value: 'recommended', label: '推荐' },
  { value: 'sales', label: '人气' },
  { value: 'newest', label: '最新' },
  { value: 'price-asc', label: '价格 ↑' },
  { value: 'price-desc', label: '价格 ↓' }
]

const keyword = ref('')
const categoryId = ref('')
const sort = ref('recommended')
const page = ref(1)
const pageSize = 12

const activeFilters = computed(() => {
  const list = []

  if (keyword.value) {
    list.push({ key: 'keyword', label: `关键词：${keyword.value}` })
  }

  if (categoryId.value) {
    const matched = categories.value.find(
        (item) => String(item.id) === categoryId.value
    )
    list.push({
      key: 'category',
      label: `分类：${matched?.name || categoryId.value}`
    })
  }

  const sortOption = SORT_OPTIONS.find(
      (item) => item.value === sort.value
  )
  if (sortOption && sort.value !== 'recommended') {
    list.push({ key: 'sort', label: `排序：${sortOption.label}` })
  }

  return list
})

function resetFilters() {
  keyword.value = ''
  categoryId.value = ''
  sort.value = 'recommended'
  applyFilters()
}

function syncFromRoute() {
  keyword.value = String(route.query.keyword || '')
  categoryId.value = String(route.query.categoryId || '')
  sort.value = String(route.query.sort || 'recommended')
  page.value = Number(route.query.page || 1)
}

async function loadProducts() {
  loading.value = true

  try {
    const data = await request.get('/public/products', {
      params: {
        page: page.value,
        size: pageSize,
        keyword: keyword.value || undefined,
        categoryId: categoryId.value || undefined,
        sort: sort.value
      }
    })

    products.value = data.records
    total.value = data.total
  } finally {
    loading.value = false
  }
}

function applyFilters(resetPage = true) {
  if (resetPage) {
    page.value = 1
  }

  router.push({
    name: 'products',
    query: {
      ...(keyword.value
          ? { keyword: keyword.value }
          : {}),
      ...(categoryId.value
          ? { categoryId: categoryId.value }
          : {}),
      ...(sort.value !== 'recommended'
          ? { sort: sort.value }
          : {}),
      ...(page.value > 1
          ? { page: page.value }
          : {})
    }
  })
}

function selectCategory(id) {
  categoryId.value = String(id || '')
  applyFilters()
}

function goPage(nextPage) {
  page.value = nextPage
  applyFilters(false)
}

watch(
    () => route.query,
    async () => {
      syncFromRoute()
      await loadProducts()
    }
)

onMounted(async () => {
  syncFromRoute()

  categories.value = await request.get(
      '/public/categories'
  )

  await loadProducts()
})
</script>

<template>
  <div class="container page-container">
    <header class="market-header">
      <div>
        <span class="eyebrow">风物市集</span>
        <h1>挑一件有来处的开封好物</h1>
        <p>非遗、宋韵、糕点与茶香，都值得被认真看见。</p>
      </div>
    </header>

    <section class="filters">
      <div class="filter-row">
        <span>分类</span>

        <button
            :class="{ active: !categoryId }"
            type="button"
            @click="selectCategory('')"
        >
          全部
        </button>

        <button
            v-for="category in categories"
            :key="category.id"
            :class="{
            active: categoryId === String(category.id)
          }"
            type="button"
            @click="selectCategory(category.id)"
        >
          {{ category.name }}
        </button>
      </div>

      <form class="search-row" @submit.prevent="applyFilters()">
        <label class="market-search">
          <span class="search-icon" aria-hidden="true">
            <svg viewBox="0 0 20 20" width="16" height="16">
              <circle cx="8.5" cy="8.5" r="5.5" fill="none"
                      stroke="currentColor" stroke-width="1.7" />
              <path d="M12.8 12.8 L17 17" stroke="currentColor"
                    stroke-width="1.7" stroke-linecap="round" />
            </svg>
          </span>

          <input
              v-model="keyword"
              placeholder="试试搜「汴绣」「菊花茶」「官瓷」"
              aria-label="搜索风物"
          />

          <button
              v-if="keyword"
              class="search-clear"
              type="button"
              aria-label="清空关键词"
              @click="keyword = ''; applyFilters()"
          >
            ×
          </button>
        </label>

        <button class="ink-button small" type="submit">
          搜索
        </button>

        <div class="sort-group" role="group" aria-label="排序方式">
          <button
              v-for="option in SORT_OPTIONS"
              :key="option.value"
              :class="{ active: sort === option.value }"
              type="button"
              @click="sort = option.value; applyFilters()"
          >
            {{ option.label }}
          </button>
        </div>
      </form>
    </section>

    <div class="result-bar">
      <div class="result-count">
        共找到 <strong>{{ total }}</strong> 件风物
      </div>

      <div v-if="activeFilters.length" class="active-filters">
        <span
            v-for="filter in activeFilters"
            :key="filter.key"
            class="filter-chip"
        >
          {{ filter.label }}
        </span>

        <button class="clear-all" type="button" @click="resetFilters">
          清空筛选
        </button>
      </div>
    </div>

    <div v-if="loading" class="skeleton-grid">
      <div v-for="n in 8" :key="n" class="skeleton-card">
        <div class="skeleton-image"></div>
        <div class="skeleton-line wide"></div>
        <div class="skeleton-line"></div>
      </div>
    </div>

    <div v-else-if="products.length" class="product-grid">
      <ProductCard
          v-for="product in products"
          :key="product.id"
          :product="product"
      />
    </div>

    <div v-else class="empty-state">
      <h3>没有找到相符的风物</h3>
      <p>
        换个关键词试试，比如「汴绣」「菊花茶」，
        或者看看全部 25 件风物。
      </p>
      <button
          class="outline-button"
          type="button"
          @click="keyword = ''; categoryId = ''; applyFilters()"
      >
        重置筛选
      </button>
    </div>

    <nav v-if="total > pageSize" class="pagination">
      <button
          :disabled="page <= 1"
          type="button"
          @click="goPage(page - 1)"
      >
        上一页
      </button>

      <span>
        第 {{ page }} / {{ Math.ceil(total / pageSize) }} 页
      </span>

      <button
          :disabled="page >= Math.ceil(total / pageSize)"
          type="button"
          @click="goPage(page + 1)"
      >
        下一页
      </button>
    </nav>
  </div>
</template>

<style scoped>
.market-header {
  padding: 34px 38px;
  color: #f1e6d5;
  background: #2f4338;
}

.market-header h1 {
  margin: 0;
  font-family: var(--serif);
  font-size: clamp(34px, 5vw, 54px);
  font-weight: 500;
}

.market-header .eyebrow {
  color: #ddb97f;
}

.market-header p {
  margin: 10px 0 0;
  color: #c5c8c0;
}

.filters {
  margin: 22px 0 18px;
  border: 1px solid var(--line);
  background: var(--surface);
}

.filter-row,
.search-row {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
  padding: 14px 18px;
}

.filter-row {
  border-bottom: 1px solid var(--line);
}

.filter-row > span {
  margin-right: 8px;
  color: var(--ink-soft);
  font-size: 12px;
}

.filter-row button {
  padding: 6px 12px;
  color: var(--ink-soft);
  background: transparent;
  border: 1px solid transparent;
  cursor: pointer;
}

.filter-row button.active {
  color: var(--red);
  background: rgba(159, 45, 34, 0.06);
  border-color: rgba(159, 45, 34, 0.22);
}

.market-search {
  flex: 1;
  min-width: 260px;
  display: flex;
  align-items: center;
  gap: 8px;
  height: 42px;
  padding: 0 6px 0 14px;
  background: var(--surface-solid);
  border: 1px solid var(--line);
  border-radius: 999px;
  transition: border-color 0.2s ease, box-shadow 0.2s ease;
}

.market-search:focus-within {
  border-color: rgba(159, 45, 34, 0.5);
  box-shadow: 0 0 0 3px rgba(159, 45, 34, 0.08);
}

.market-search .search-icon {
  display: grid;
  place-items: center;
  color: #a2978a;
  flex-shrink: 0;
}

.market-search:focus-within .search-icon {
  color: var(--red);
}

.market-search input {
  flex: 1;
  min-width: 0;
  height: 100%;
  padding: 0;
  color: #332c25;
  background: transparent;
  border: 0;
  outline: none;
  font-size: 13px;
}

.market-search input::placeholder {
  color: #a99e90;
}

.market-search .search-clear {
  width: 20px;
  height: 20px;
  display: grid;
  place-items: center;
  padding: 0;
  color: #8d8477;
  background: var(--surface-sunk);
  border: 0;
  border-radius: 50%;
  cursor: pointer;
  font-size: 13px;
  line-height: 1;
}

.market-search .search-clear:hover {
  color: #fff;
  background: var(--red);
}

.sort-group {
  display: inline-flex;
  padding: 3px;
  background: #f3ecdf;
  border: 1px solid var(--line);
  border-radius: 999px;
}

.sort-group button {
  padding: 6px 12px;
  color: #7a7064;
  background: transparent;
  border: 0;
  border-radius: 999px;
  cursor: pointer;
  font-size: 12px;
  white-space: nowrap;
  transition: 0.18s ease;
}

.sort-group button:hover {
  color: var(--red);
}

.sort-group button.active {
  color: #fff8ec;
  background: var(--red);
  box-shadow: 0 4px 12px rgba(159, 45, 34, 0.18);
}

.result-bar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  margin: 18px 0;
}

.result-count {
  color: var(--ink-soft);
  font-size: 12px;
}

.result-count strong {
  color: var(--red);
  font-size: 15px;
}

.active-filters {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
}

.filter-chip {
  padding: 4px 10px;
  color: #6d6154;
  background: var(--surface-chip);
  border: 1px solid rgba(85, 65, 42, 0.12);
  border-radius: 999px;
  font-size: 11px;
}

.clear-all {
  padding: 4px 6px;
  color: var(--red);
  background: transparent;
  border: 0;
  cursor: pointer;
  font-size: 11px;
  text-decoration: underline;
  text-underline-offset: 3px;
}

.skeleton-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: 20px;
}

.skeleton-card {
  padding-bottom: 18px;
  background: var(--surface);
  border: 1px solid var(--line);
}

.skeleton-image {
  aspect-ratio: 1 / 0.9;
  background: linear-gradient(100deg, var(--surface-sunk) 30%, #f7f1e6 50%, var(--surface-sunk) 70%);
  background-size: 220% 100%;
  animation: shimmer 1.3s infinite linear;
}

.skeleton-line {
  height: 10px;
  margin: 14px 16px 0;
  background: var(--surface-sunk);
}

.skeleton-line.wide {
  height: 14px;
  width: 62%;
}

@keyframes shimmer {
  from { background-position: 120% 0; }
  to { background-position: -120% 0; }
}

.pagination {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 18px;
  margin-top: 36px;
}

.pagination button {
  min-height: 36px;
  padding: 0 16px;
  border: 1px solid var(--line);
  background: var(--paper-light);
  cursor: pointer;
}

.pagination span {
  color: var(--ink-soft);
  font-size: 12px;
}
</style>
