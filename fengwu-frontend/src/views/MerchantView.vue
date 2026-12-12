<!-- 商家工作台：经营概览、商品管理、订单履约、评价回复、店铺设置 -->
<script setup>
import { onMounted, reactive, ref } from 'vue'
import request from '../api/request'
import { useAuthStore } from '../stores/auth'
import { toast } from '../utils/dialog'

const auth = useAuthStore()

const activeTab = ref('dashboard')
const loading = ref(true)
const dashboard = ref(null)
const products = ref([])
const orders = ref([])
const reviews = ref([])
const shop = ref(null)

const showProductForm = ref(false)
const editingProduct = ref(null)

const productForm = reactive({
  categoryId: 1,
  name: '',
  subtitle: '',
  price: 49,
  stock: 30,
  cover: '/assets/photos/products/1-embroidery.jpg',
  images: '',
  tags: '开封,手作',
  origin: '开封·龙亭区',
  story: '',
  craft: '',
  shippingNote: '48小时内发货'
})

async function loadDashboard() {
  dashboard.value = await request.get(
      '/merchant/dashboard'
  )
}

async function loadProducts() {
  products.value = await request.get(
      '/merchant/products'
  )
}

async function loadOrders() {
  orders.value = await request.get('/merchant/orders')
}

async function loadReviews() {
  reviews.value = await request.get('/merchant/reviews')
}

async function loadShop() {
  shop.value = await request.get('/merchant/shop')
}

async function loadActive() {
  loading.value = true

  try {
    if (activeTab.value === 'dashboard') {
      await loadDashboard()
    } else if (activeTab.value === 'products') {
      await loadProducts()
    } else if (activeTab.value === 'orders') {
      await loadOrders()
    } else if (activeTab.value === 'reviews') {
      await loadReviews()
    } else {
      await loadShop()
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

function openProduct(item = null) {
  editingProduct.value = item

  Object.assign(productForm, item || {
    categoryId: 1,
    name: '',
    subtitle: '',
    price: 49,
    stock: 30,
    cover: '/assets/photos/products/1-embroidery.jpg',
    images: '',
    tags: '开封,手作',
    origin: '开封·龙亭区',
    story: '',
    craft: '',
    shippingNote: '48小时内发货'
  })

  showProductForm.value = true
}

async function saveProduct() {
  try {
    if (editingProduct.value) {
      await request.put(
          `/merchant/products/${editingProduct.value.id}`,
          productForm
      )
    } else {
      await request.post(
          '/merchant/products',
          productForm
      )
    }

    showProductForm.value = false
    await loadProducts()
  } catch (error) {
    toast(error.message)
  }
}

async function submitProduct(item) {
  try {
    await request.post(
        `/merchant/products/${item.id}/submit`
    )
    await loadProducts()
  } catch (error) {
    toast(error.message)
  }
}

async function ship(order) {
  const logisticsNo = window.prompt(
      '请输入模拟物流单号',
      `FWLY${Date.now()}`
  )

  if (!logisticsNo) {
    return
  }

  try {
    await request.post(
        `/merchant/orders/${order.id}/ship`,
        { logisticsNo }
    )

    await loadOrders()
  } catch (error) {
    toast(error.message)
  }
}

async function reply(item) {
  const content = window.prompt('请输入回复内容')

  if (!content) {
    return
  }

  try {
    await request.post(
        `/merchant/reviews/${item.id}/reply`,
        { reply: content }
    )

    await loadReviews()
  } catch (error) {
    toast(error.message)
  }
}

onMounted(loadActive)
</script>

<template>
  <div class="container page-container">
    <header class="merchant-header">
      <div>
        <span class="eyebrow">商家工作台</span>
        <h1>{{ auth.user?.nickname }}</h1>
        <p>管理商品、订单、评价与经营数据。</p>
      </div>
    </header>

    <div class="merchant-layout">
      <aside class="merchant-nav">
        <button
            v-for="tab in [
            ['dashboard', '经营概览'],
            ['products', '商品管理'],
            ['orders', '订单履约'],
            ['reviews', '评价回复'],
            ['shop', '店铺设置']
          ]"
            :key="tab[0]"
            :class="{ active: activeTab === tab[0] }"
            type="button"
            @click="switchTab(tab[0])"
        >
          {{ tab[1] }}
        </button>
      </aside>

      <main class="merchant-content">
        <div v-if="loading" class="loading-block">
          正在加载商家数据
        </div>

        <template v-else-if="activeTab === 'dashboard'">
          <div class="stats-grid">
            <article>
              <span>累计订单</span>
              <strong>{{ dashboard?.orders || 0 }}</strong>
            </article>
            <article>
              <span>模拟销售额</span>
              <strong>
                ¥{{ Number(dashboard?.sales || 0).toFixed(2) }}
              </strong>
            </article>
            <article>
              <span>待发货</span>
              <strong>{{ dashboard?.pendingShipment || 0 }}</strong>
            </article>
            <article>
              <span>库存预警</span>
              <strong>{{ dashboard?.lowStock || 0 }}</strong>
            </article>
          </div>

          <section class="panel recent-orders">
            <div class="panel-header">
              <h2>最近订单</h2>
            </div>

            <div
                v-for="order in dashboard?.recentOrders || []"
                :key="order.id"
                class="recent-row"
            >
              <span>{{ order.orderNo }}</span>
              <strong>
                ¥{{ Number(order.totalAmount).toFixed(2) }}
              </strong>
              <span>{{ order.status }}</span>
            </div>
          </section>
        </template>

        <template v-else-if="activeTab === 'products'">
          <div class="section-actions">
            <h2>商品管理</h2>
            <button
                class="ink-button"
                type="button"
                @click="openProduct()"
            >
              ＋ 新建商品
            </button>
          </div>

          <div class="table-wrap">
            <table class="data-table">
              <thead>
              <tr>
                <th>商品</th>
                <th>价格</th>
                <th>库存</th>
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
                <td>
                  ¥{{ Number(item.price).toFixed(2) }}
                </td>
                <td>{{ item.stock }}</td>
                <td>{{ item.status }}</td>
                <td>
                  <button
                      class="text-button"
                      type="button"
                      @click="openProduct(item)"
                  >
                    编辑
                  </button>

                  <button
                      v-if="
                        item.status === 'DRAFT' ||
                        item.status === 'REJECTED' ||
                        item.status === 'OFFLINE'
                      "
                      class="text-button"
                      type="button"
                      @click="submitProduct(item)"
                  >
                    提交审核
                  </button>
                </td>
              </tr>
              </tbody>
            </table>
          </div>
        </template>

        <template v-else-if="activeTab === 'orders'">
          <h2>订单履约</h2>

          <div class="order-list">
            <article
                v-for="order in orders"
                :key="order.id"
                class="panel order-card"
            >
              <div>
                <strong>{{ order.orderNo }}</strong>
                <p>{{ order.addressSnapshot }}</p>
              </div>

              <div>
                <span>{{ order.status }}</span>
                <strong>
                  ¥{{ Number(order.totalAmount).toFixed(2) }}
                </strong>
              </div>

              <button
                  v-if="order.status === 'PENDING_SHIPMENT'"
                  class="ink-button small"
                  type="button"
                  @click="ship(order)"
              >
                发货
              </button>
            </article>
          </div>
        </template>

        <template v-else-if="activeTab === 'reviews'">
          <h2>评价回复</h2>

          <article
              v-for="item in reviews"
              :key="item.id"
              class="panel review-card"
          >
            <div>
              <strong>{{ item.userName }}</strong>
              <span>{{ '★'.repeat(item.rating) }}</span>
            </div>

            <p>{{ item.content }}</p>

            <div v-if="item.reply" class="reply">
              回复：{{ item.reply }}
            </div>

            <button
                class="outline-button small"
                type="button"
                @click="reply(item)"
            >
              {{ item.reply ? '修改回复' : '回复评价' }}
            </button>
          </article>
        </template>

        <template v-else>
          <h2>店铺设置</h2>

          <section class="panel shop-card">
            <img :src="shop?.cover" :alt="shop?.name" />
            <div>
              <h3>{{ shop?.name }}</h3>
              <p>{{ shop?.intro }}</p>
              <span>{{ shop?.address }}</span>
            </div>
          </section>
        </template>
      </main>
    </div>

    <div
        v-if="showProductForm"
        class="modal-mask"
        @click.self="showProductForm = false"
    >
      <div class="modal-card">
        <div class="modal-header">
          <h3>
            {{ editingProduct ? '编辑商品' : '新建商品' }}
          </h3>
          <button
              class="modal-close"
              type="button"
              @click="showProductForm = false"
          >
            ×
          </button>
        </div>

        <form
            class="modal-body form-grid"
            @submit.prevent="saveProduct"
        >
          <div class="form-field">
            <label>商品名称</label>
            <input v-model="productForm.name" />
          </div>

          <div class="form-field">
            <label>分类编号</label>
            <input
                v-model.number="productForm.categoryId"
                type="number"
            />
          </div>

          <div class="form-field full">
            <label>副标题</label>
            <input v-model="productForm.subtitle" />
          </div>

          <div class="form-field">
            <label>价格</label>
            <input
                v-model.number="productForm.price"
                type="number"
                step="0.01"
            />
          </div>

          <div class="form-field">
            <label>库存</label>
            <input
                v-model.number="productForm.stock"
                type="number"
            />
          </div>

          <div class="form-field full">
            <label>封面地址</label>
            <input v-model="productForm.cover" />
          </div>

          <div class="form-field full">
            <label>文化故事</label>
            <textarea v-model="productForm.story" />
          </div>

          <div class="form-field full">
            <label>工艺说明</label>
            <textarea v-model="productForm.craft" />
          </div>

          <div class="form-actions full">
            <button
                class="ghost-button"
                type="button"
                @click="showProductForm = false"
            >
              取消
            </button>
            <button class="ink-button" type="submit">
              保存草稿
            </button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<style scoped>
.merchant-header {
  padding: 30px 36px;
  color: #f0e6d5;
  background: #2c3a31;
}

.merchant-header h1 {
  margin: 0;
  font-family: var(--serif);
  font-size: 34px;
  font-weight: 500;
}

.merchant-header p {
  color: #bbb8af;
  font-size: 12px;
}

.merchant-layout {
  display: grid;
  grid-template-columns: 180px 1fr;
  gap: 20px;
  margin-top: 22px;
}

.merchant-nav {
  display: grid;
  align-content: start;
  border: 1px solid var(--line);
  background: var(--surface);
}

.merchant-nav button {
  padding: 15px 17px;
  color: var(--ink-soft);
  text-align: left;
  border: 0;
  border-bottom: 1px solid var(--line);
  background: transparent;
  cursor: pointer;
}

.merchant-nav button.active {
  color: var(--red);
  background: rgba(159, 45, 34, 0.045);
  font-weight: 600;
}

.merchant-content {
  min-width: 0;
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

.recent-orders {
  margin-top: 18px;
}

.recent-row {
  display: grid;
  grid-template-columns: 1fr auto auto;
  gap: 15px;
  padding: 13px 18px;
  border-bottom: 1px solid var(--line);
  font-size: 12px;
}

.recent-row strong {
  color: var(--red);
}

.section-actions {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 16px;
}

.section-actions h2,
.merchant-content > h2 {
  font-family: var(--serif);
}

.order-list {
  display: grid;
  gap: 12px;
}

.order-card {
  display: grid;
  grid-template-columns: 1fr auto auto;
  align-items: center;
  gap: 18px;
  padding: 16px;
}

.order-card p {
  margin: 6px 0 0;
  color: var(--ink-soft);
  font-size: 11px;
}

.order-card > div:nth-child(2) {
  display: grid;
  justify-items: end;
  gap: 5px;
}

.order-card > div:nth-child(2) strong {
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

.reply {
  margin-bottom: 12px;
  padding: 9px;
  background: var(--paper-deep);
  font-size: 12px;
}

.shop-card {
  display: flex;
  align-items: center;
  gap: 20px;
  padding: 18px;
}

.shop-card img {
  width: 130px;
  aspect-ratio: 1.3;
  object-fit: cover;
}

@media (max-width: 850px) {
  .merchant-layout {
    grid-template-columns: 1fr;
  }

  .merchant-nav {
    grid-template-columns: repeat(5, 1fr);
  }

  .merchant-nav button {
    padding: 12px 5px;
    text-align: center;
    border-right: 1px solid var(--line);
    border-bottom: 0;
    font-size: 11px;
  }

  .stats-grid {
    grid-template-columns: 1fr 1fr;
  }
}
</style>