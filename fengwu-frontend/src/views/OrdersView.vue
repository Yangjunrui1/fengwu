<!-- 我的订单：按状态分栏，支付、取消、确认收货、评价入口 -->
<script setup>
import { onMounted, ref } from 'vue'
import request from '../api/request'
import { confirmDialog, toast } from '../utils/dialog'

const orders = ref([])
const loading = ref(true)
const activeStatus = ref('')
const busyId = ref(null)

const tabs = [
  { value: '', label: '全部订单' },
  { value: 'PENDING_PAYMENT', label: '待支付' },
  { value: 'PENDING_SHIPMENT', label: '待发货' },
  { value: 'PENDING_RECEIPT', label: '待收货' },
  { value: 'COMPLETED', label: '已完成' },
  { value: 'CANCELLED', label: '已取消' }
]

const statusLabels = {
  PENDING_PAYMENT: '待支付',
  PENDING_SHIPMENT: '待发货',
  PENDING_RECEIPT: '待收货',
  COMPLETED: '已完成',
  CANCELLED: '已取消'
}

async function loadOrders() {
  loading.value = true

  try {
    orders.value = await request.get('/user/orders', {
      params: {
        status: activeStatus.value || undefined
      }
    })
  } catch (error) {
    toast(error.message)
  } finally {
    loading.value = false
  }
}

async function action(order, type) {
  const messages = {
    pay: '确定进行模拟支付吗？',
    cancel: '取消订单后会恢复库存，确定继续吗？',
    confirm: '确认已经收到商品吗？'
  }

  const confirmed = await confirmDialog({
    title: type === 'cancel' ? '取消订单' : '确认收货',
    message: messages[type],
    okText: type === 'cancel' ? '取消订单' : '确认收货',
    cancelText: '返回',
    danger: type === 'cancel'
  })

  if (!confirmed) {
    return
  }

  busyId.value = `${order.id}-${type}`

  try {
    await request.post(`/user/orders/${order.id}/${type}`)
    await loadOrders()
  } catch (error) {
    toast(error.message)
  } finally {
    busyId.value = null
  }
}

async function review(item) {
  const ratingText = window.prompt(
      '请输入1到5星评分',
      '5'
  )

  if (!ratingText) {
    return
  }

  const rating = Number(ratingText)
  const content = window.prompt(
      '请输入至少5个字的评价内容'
  )

  if (!content || content.trim().length < 5) {
    toast('评价内容不能少于5个字')
    return
  }

  try {
    await request.post(
        `/user/order-items/${item.id}/review`,
        {
          rating,
          content
        }
    )

    toast('评价发布成功')
    await loadOrders()
  } catch (error) {
    toast(error.message)
  }
}

function dateText(value) {
  return value
      ? String(value).replace('T', ' ').slice(0, 16)
      : '-'
}

onMounted(loadOrders)
</script>

<template>
  <div class="container page-container">
    <div class="page-heading">
      <div>
        <span class="eyebrow">我的订单</span>
        <h1>每一份风物的去向</h1>
        <p>订单状态遵循固定流转规则，操作由后端严格校验。</p>
      </div>
    </div>

    <div class="tabs">
      <button
          v-for="tab in tabs"
          :key="tab.value"
          :class="{ active: activeStatus === tab.value }"
          type="button"
          @click="activeStatus = tab.value; loadOrders()"
      >
        {{ tab.label }}
      </button>
    </div>

    <div v-if="loading" class="loading-block">
      正在查询订单
    </div>

    <div v-else-if="!orders.length" class="empty-state">
      <h3>这一栏还没有订单</h3>
      <p>去市集挑一件带着开封故事的好物吧。</p>
      <RouterLink to="/products" class="ink-button">
        去逛市集
      </RouterLink>
    </div>

    <div v-else class="order-list">
      <article
          v-for="order in orders"
          :key="order.id"
          class="order-card panel"
      >
        <header>
          <div>
            <span>{{ dateText(order.createdAt) }}</span>
            <strong>订单号 {{ order.orderNo }}</strong>
          </div>

          <div>
            <span>{{ order.shopName }}</span>
            <b>
              {{ statusLabels[order.status] || order.status }}
            </b>
          </div>
        </header>

        <div class="order-body">
          <div class="order-items">
            <div
                v-for="item in order.items"
                :key="item.id"
                class="order-item"
            >
              <RouterLink
                  :to="`/products/${item.productId}`"
              >
                <img
                    :src="item.productCover"
                    :alt="item.productName"
                />
              </RouterLink>

              <div>
                <RouterLink
                    :to="`/products/${item.productId}`"
                >
                  {{ item.productName }}
                </RouterLink>
                <span>
                  ¥{{ Number(item.price).toFixed(2) }}
                  × {{ item.quantity }}
                </span>
              </div>

              <button
                  v-if="
                  order.status === 'COMPLETED' &&
                  !item.reviewed
                "
                  class="ghost-button small"
                  type="button"
                  @click="review(item)"
              >
                去评价
              </button>

              <span
                  v-else-if="
                  order.status === 'COMPLETED' &&
                  item.reviewed
                "
                  class="reviewed"
              >
                已评价
              </span>
            </div>
          </div>

          <div class="order-total">
            <span>订单金额</span>
            <strong>
              ¥{{ Number(order.totalAmount).toFixed(2) }}
            </strong>
          </div>
        </div>

        <footer>
          <div class="order-info">
            <span v-if="order.addressSnapshot">
              收货：{{ order.addressSnapshot }}
            </span>
            <span v-if="order.logisticsNo">
              模拟物流：{{ order.logisticsNo }}
            </span>
          </div>

          <div class="order-actions">
            <button
                v-if="
                order.status === 'PENDING_PAYMENT' ||
                order.status === 'PENDING_SHIPMENT'
              "
                class="ghost-button small"
                :disabled="
                busyId === `${order.id}-cancel`
              "
                type="button"
                @click="action(order, 'cancel')"
            >
              取消订单
            </button>

            <button
                v-if="order.status === 'PENDING_PAYMENT'"
                class="ink-button small"
                :disabled="busyId === `${order.id}-pay`"
                type="button"
                @click="action(order, 'pay')"
            >
              模拟支付
            </button>

            <button
                v-if="order.status === 'PENDING_RECEIPT'"
                class="ink-button small"
                :disabled="
                busyId === `${order.id}-confirm`
              "
                type="button"
                @click="action(order, 'confirm')"
            >
              确认收货
            </button>
          </div>
        </footer>
      </article>
    </div>
  </div>
</template>

<style scoped>
.order-list {
  display: grid;
  gap: 16px;
  margin-top: 20px;
}

.order-card > header {
  display: flex;
  justify-content: space-between;
  gap: 20px;
  padding: 14px 18px;
  color: var(--ink-soft);
  background: rgba(239, 228, 209, 0.42);
  font-size: 11px;
}

.order-card > header > div {
  display: flex;
  gap: 14px;
}

.order-card > header strong {
  color: var(--ink);
}

.order-card > header b {
  color: var(--red);
}

.order-body {
  display: grid;
  grid-template-columns: 1fr 160px;
  gap: 18px;
  padding: 18px;
}

.order-items {
  display: grid;
  gap: 12px;
}

.order-item {
  display: grid;
  grid-template-columns: 68px 1fr auto;
  align-items: center;
  gap: 12px;
}

.order-item img {
  width: 68px;
  aspect-ratio: 1;
  object-fit: cover;
}

.order-item > div > a {
  display: block;
  margin-bottom: 5px;
  font-family: var(--serif);
  text-decoration: none;
}

.order-item > div > span {
  color: var(--ink-soft);
  font-size: 11px;
}

.reviewed {
  color: var(--jade);
  font-size: 11px;
}

.order-total {
  display: grid;
  align-content: center;
  justify-items: end;
  border-left: 1px solid var(--line);
}

.order-total span {
  color: var(--ink-soft);
  font-size: 10px;
}

.order-total strong {
  margin-top: 6px;
  color: var(--red);
  font-family: var(--serif);
  font-size: 22px;
}

.order-card > footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 18px;
  padding: 13px 18px;
  border-top: 1px solid var(--line);
}

.order-info {
  display: grid;
  gap: 5px;
  color: var(--ink-soft);
  font-size: 10px;
}

.order-actions {
  display: flex;
  gap: 8px;
}

@media (max-width: 700px) {
  .order-card > header,
  .order-card > footer {
    align-items: flex-start;
    flex-direction: column;
  }

  .order-card > header > div {
    flex-direction: column;
    gap: 5px;
  }

  .order-body {
    grid-template-columns: 1fr;
  }

  .order-total {
    justify-items: start;
    padding-top: 12px;
    border-top: 1px solid var(--line);
    border-left: 0;
  }
}
</style>