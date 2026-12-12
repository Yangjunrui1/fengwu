<!-- 管理后台：看板、商家审核、商品审核、用户管理、评价管理、分类管理 -->
<script setup>
import { onMounted, reactive, ref } from 'vue'
import request from '../api/request'
import { toast } from '../utils/dialog'

const activeTab = ref('dashboard')
const loading = ref(true)

const dashboard = ref(null)
const applies = ref([])
const products = ref([])
const users = ref([])
const reviews = ref([])
const categories = ref([])

const categoryForm = reactive({
  name: '',
  icon: '',
  description: '',
  sortOrder: 99,
  enabled: true
})

const tabs = [
  { value: 'dashboard', label: '平台看板' },
  { value: 'applies', label: '商家审核' },
  { value: 'products', label: '商品审核' },
  { value: 'users', label: '用户管理' },
  { value: 'reviews', label: '评价管理' },
  { value: 'categories', label: '分类管理' }
]

async function loadDashboard() {
  dashboard.value = await request.get(
      '/admin/dashboard'
  )
}

async function loadApplies() {
  applies.value = await request.get(
      '/admin/merchant-applies'
  )
}

async function loadProducts() {
  products.value = await request.get('/admin/products')
}

async function loadUsers() {
  users.value = await request.get('/admin/users')
}

async function loadReviews() {
  reviews.value = await request.get('/admin/reviews')
}

async function loadCategories() {
  categories.value = await request.get(
      '/admin/categories'
  )
}

async function loadActive() {
  loading.value = true

  try {
    if (activeTab.value === 'dashboard') {
      await loadDashboard()
    } else if (activeTab.value === 'applies') {
      await loadApplies()
    } else if (activeTab.value === 'products') {
      await loadProducts()
    } else if (activeTab.value === 'users') {
      await loadUsers()
    } else if (activeTab.value === 'reviews') {
      await loadReviews()
    } else {
      await loadCategories()
    }
  } catch (error) {
    toast(error.message)
  } finally {
    loading.value = false
  }
}

function switchTab(tab) {
  activeTab.value = tab
  loadActive()
}

async function approveApply(item) {
  try {
    await request.post(
        `/admin/merchant-applies/${item.id}/approve`
    )
    await loadApplies()
  } catch (error) {
    toast(error.message)
  }
}

async function rejectApply(item) {
  const reason = window.prompt('请输入驳回原因')

  if (!reason) {
    return
  }

  try {
    await request.post(
        `/admin/merchant-applies/${item.id}/reject`,
        { reason }
    )
    await loadApplies()
  } catch (error) {
    toast(error.message)
  }
}

async function approveProduct(item) {
  try {
    await request.post(
        `/admin/products/${item.id}/approve`
    )
    await loadProducts()
  } catch (error) {
    toast(error.message)
  }
}

async function rejectProduct(item) {
  const reason = window.prompt('请输入驳回原因')

  if (!reason) {
    return
  }

  try {
    await request.post(
        `/admin/products/${item.id}/reject`,
        { reason }
    )
    await loadProducts()
  } catch (error) {
    toast(error.message)
  }
}

async function toggleUser(item) {
  const status =
      item.status === 'ACTIVE' ? 'DISABLED' : 'ACTIVE'

  try {
    await request.put(
        `/admin/users/${item.id}/status`,
        { status }
    )
    await loadUsers()
  } catch (error) {
    toast(error.message)
  }
}

async function toggleReview(item) {
  const status =
      item.status === 'VISIBLE' ? 'HIDDEN' : 'VISIBLE'

  try {
    await request.put(
        `/admin/reviews/${item.id}/status`,
        { status }
    )
    await loadReviews()
  } catch (error) {
    toast(error.message)
  }
}

async function createCategory() {
  try {
    await request.post('/admin/categories', categoryForm)

    Object.assign(categoryForm, {
      name: '',
      icon: '',
      description: '',
      sortOrder: 99,
      enabled: true
    })

    await loadCategories()
  } catch (error) {
    toast(error.message)
  }
}

onMounted(loadActive)
</script>

<template>
  <div class="container page-container">
    <header class="admin-header">
      <span class="eyebrow">平台运营</span>
      <h1>汴京风物集 · 管理后台</h1>
      <p>审核内容、维护秩序，并从数据中看见平台经营。</p>
    </header>

    <div class="admin-layout">
      <aside class="admin-nav">
        <button
            v-for="tab in tabs"
            :key="tab.value"
            :class="{ active: activeTab === tab.value }"
            type="button"
            @click="switchTab(tab.value)"
        >
          {{ tab.label }}
        </button>
      </aside>

      <main class="admin-content">
        <div v-if="loading" class="loading-block">
          正在加载平台数据
        </div>

        <template v-else-if="activeTab === 'dashboard'">
          <div class="stats-grid">
            <article>
              <span>用户数量</span>
              <strong>{{ dashboard?.users || 0 }}</strong>
            </article>
            <article>
              <span>商家数量</span>
              <strong>{{ dashboard?.merchants || 0 }}</strong>
            </article>
            <article>
              <span>在售商品</span>
              <strong>{{ dashboard?.products || 0 }}</strong>
            </article>
            <article>
              <span>模拟交易额</span>
              <strong>
                ¥{{ Number(dashboard?.turnover || 0).toFixed(2) }}
              </strong>
            </article>
          </div>

          <section class="panel dashboard-section">
            <div class="panel-header">
              <h2>运营概览</h2>
            </div>

            <div class="overview-row">
              <span>订单总数</span>
              <strong>{{ dashboard?.orders || 0 }}</strong>
            </div>
            <div class="overview-row">
              <span>待审核商家</span>
              <strong>
                {{ dashboard?.pendingApplies || 0 }}
              </strong>
            </div>
            <div class="overview-row">
              <span>待审核商品</span>
              <strong>
                {{ dashboard?.pendingProducts || 0 }}
              </strong>
            </div>
          </section>
        </template>

        <template v-else-if="activeTab === 'applies'">
          <h2>商家申请</h2>

          <div class="table-wrap">
            <table class="data-table">
              <thead>
              <tr>
                <th>店铺</th>
                <th>申请人</th>
                <th>经营范围</th>
                <th>状态</th>
                <th>操作</th>
              </tr>
              </thead>

              <tbody>
              <tr
                  v-for="item in applies"
                  :key="item.id"
              >
                <td>{{ item.shopName }}</td>
                <td>{{ item.contactName }}</td>
                <td>{{ item.businessScope }}</td>
                <td>{{ item.status }}</td>
                <td>
                  <button
                      v-if="item.status === 'PENDING'"
                      class="text-button"
                      type="button"
                      @click="approveApply(item)"
                  >
                    通过
                  </button>

                  <button
                      v-if="item.status === 'PENDING'"
                      class="text-button danger"
                      type="button"
                      @click="rejectApply(item)"
                  >
                    驳回
                  </button>
                </td>
              </tr>
              </tbody>
            </table>
          </div>
        </template>

        <template v-else-if="activeTab === 'products'">
          <h2>商品审核</h2>

          <div class="table-wrap">
            <table class="data-table">
              <thead>
              <tr>
                <th>商品</th>
                <th>店铺</th>
                <th>价格</th>
                <th>状态</th>
                <th>操作</th>
              </tr>
              </thead>

              <tbody>
              <tr
                  v-for="item in products"
                  :key="item.id"
              >
                <td>{{ item.name }}</td>
                <td>{{ item.shopName }}</td>
                <td>
                  ¥{{ Number(item.price).toFixed(2) }}
                </td>
                <td>{{ item.status }}</td>
                <td>
                  <button
                      v-if="item.status === 'PENDING_REVIEW'"
                      class="text-button"
                      type="button"
                      @click="approveProduct(item)"
                  >
                    通过
                  </button>

                  <button
                      v-if="item.status === 'PENDING_REVIEW'"
                      class="text-button danger"
                      type="button"
                      @click="rejectProduct(item)"
                  >
                    驳回
                  </button>
                </td>
              </tr>
              </tbody>
            </table>
          </div>
        </template>

        <template v-else-if="activeTab === 'users'">
          <h2>用户管理</h2>

          <div class="table-wrap">
            <table class="data-table">
              <thead>
              <tr>
                <th>用户</th>
                <th>昵称</th>
                <th>角色</th>
                <th>状态</th>
                <th>操作</th>
              </tr>
              </thead>

              <tbody>
              <tr
                  v-for="item in users"
                  :key="item.id"
              >
                <td>{{ item.username }}</td>
                <td>{{ item.nickname }}</td>
                <td>{{ item.role }}</td>
                <td>{{ item.status }}</td>
                <td>
                  <button
                      v-if="item.role !== 'ADMIN'"
                      class="text-button"
                      type="button"
                      @click="toggleUser(item)"
                  >
                    {{
                      item.status === 'ACTIVE'
                          ? '禁用'
                          : '启用'
                    }}
                  </button>
                </td>
              </tr>
              </tbody>
            </table>
          </div>
        </template>

        <template v-else-if="activeTab === 'reviews'">
          <h2>评价管理</h2>

          <article
              v-for="item in reviews"
              :key="item.id"
              class="panel review-card"
          >
            <div>
              <strong>{{ item.userName }}</strong>
              <span>{{ item.rating }} 星</span>
            </div>

            <p>{{ item.content }}</p>
            <small>{{ item.productName }}</small>

            <button
                class="outline-button small"
                type="button"
                @click="toggleReview(item)"
            >
              {{
                item.status === 'VISIBLE'
                    ? '隐藏评价'
                    : '恢复显示'
              }}
            </button>
          </article>
        </template>

        <template v-else>
          <h2>分类管理</h2>

          <form
              class="panel-body form-grid category-form"
              @submit.prevent="createCategory"
          >
            <div class="form-field">
              <label>分类名称</label>
              <input v-model="categoryForm.name" />
            </div>

            <div class="form-field">
              <label>单字图标</label>
              <input v-model="categoryForm.icon" maxlength="1" />
            </div>

            <div class="form-field full">
              <label>分类说明</label>
              <input v-model="categoryForm.description" />
            </div>

            <div class="form-actions full">
              <button class="ink-button" type="submit">
                新建分类
              </button>
            </div>
          </form>

          <div class="category-list">
            <article
                v-for="item in categories"
                :key="item.id"
                class="panel"
            >
              <span>{{ item.icon }}</span>
              <div>
                <strong>{{ item.name }}</strong>
                <p>{{ item.description }}</p>
              </div>
            </article>
          </div>
        </template>
      </main>
    </div>
  </div>
</template>

<style scoped>
.admin-header {
  padding: 30px 36px;
  color: #f0e5d4;
  background: #29362f;
}

.admin-header .eyebrow {
  color: #dcb981;
}

.admin-header h1 {
  margin: 0;
  font-family: var(--serif);
  font-size: 34px;
  font-weight: 500;
}

.admin-header p {
  color: #bcb8af;
  font-size: 12px;
}

.admin-layout {
  display: grid;
  grid-template-columns: 180px 1fr;
  gap: 20px;
  margin-top: 22px;
}

.admin-nav {
  display: grid;
  align-content: start;
  border: 1px solid var(--line);
  background: var(--surface);
}

.admin-nav button {
  padding: 14px 16px;
  color: var(--ink-soft);
  text-align: left;
  border: 0;
  border-bottom: 1px solid var(--line);
  background: transparent;
  cursor: pointer;
}

.admin-nav button.active {
  color: var(--red);
  background: rgba(159, 45, 34, 0.045);
  font-weight: 600;
}

.admin-content {
  min-width: 0;
}

.admin-content > h2 {
  font-family: var(--serif);
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 14px;
}

.stats-grid article {
  padding: 19px;
  border: 1px solid var(--line);
  background: var(--paper-light);
}

.stats-grid span {
  color: var(--ink-soft);
  font-size: 11px;
}

.stats-grid strong {
  display: block;
  margin-top: 10px;
  font-family: var(--serif);
  font-size: 27px;
  font-weight: 500;
}

.dashboard-section {
  margin-top: 18px;
}

.overview-row {
  display: flex;
  justify-content: space-between;
  padding: 13px 18px;
  border-bottom: 1px solid var(--line);
  color: var(--ink-soft);
  font-size: 12px;
}

.overview-row strong {
  color: var(--red);
  font-family: var(--serif);
}

.danger {
  color: var(--red);
}

.review-card {
  margin-bottom: 12px;
  padding: 16px;
}

.review-card span {
  margin-left: 8px;
  color: #bd8a37;
  font-size: 11px;
}

.review-card p {
  line-height: 1.7;
}

.review-card small {
  display: block;
  margin-bottom: 12px;
  color: var(--ink-soft);
}

.category-form {
  margin-bottom: 16px;
}

.category-list {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
}

.category-list article {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 15px;
}

.category-list article > span {
  width: 40px;
  height: 40px;
  display: grid;
  place-items: center;
  color: var(--red);
  border: 1px solid rgba(159, 45, 34, 0.35);
  border-radius: 50%;
}

.category-list p {
  margin: 5px 0 0;
  color: var(--ink-soft);
  font-size: 11px;
}

@media (max-width: 850px) {
  .admin-layout {
    grid-template-columns: 1fr;
  }

  .admin-nav {
    grid-template-columns: repeat(3, 1fr);
  }

  .admin-nav button {
    text-align: center;
    border-right: 1px solid var(--line);
  }

  .stats-grid {
    grid-template-columns: 1fr 1fr;
  }
}
</style>