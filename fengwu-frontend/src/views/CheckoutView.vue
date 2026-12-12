<!-- 结算页：收货地址、商品清单、提交订单（下单成功弹窗） -->
<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import request from '../api/request'
import { successDialog, toast } from '../utils/dialog'

const router = useRouter()

const items = ref([])
const addresses = ref([])
const addressId = ref(null)
const loading = ref(true)
const submitting = ref(false)
const showAddressForm = ref(false)

const addressForm = reactive({
  receiver: '',
  phone: '',
  region: '河南省开封市龙亭区',
  detail: '',
  isDefault: true
})

const total = computed(() =>
    items.value.reduce(
        (sum, item) =>
            sum + Number(item.price) * item.quantity,
        0
    )
)

async function loadAddresses() {
  addresses.value = await request.get('/user/addresses')

  if (!addresses.value.length) {
    addressId.value = null
    showAddressForm.value = true
    return
  }

  const currentExists = addresses.value.some(
      (item) => item.id === addressId.value
  )

  if (!currentExists) {
    addressId.value =
        addresses.value.find((item) => item.isDefault)?.id ||
        addresses.value[0].id
  }
}

async function createAddress() {
  try {
    const id = await request.post(
        '/user/addresses',
        addressForm
    )

    showAddressForm.value = false
    await loadAddresses()
    addressId.value = id
  } catch (error) {
    toast(error.message)
  }
}

async function submitOrder() {
  if (!addressId.value) {
    toast('请先填写收货地址')
    return
  }

  submitting.value = true

  try {
    const orders = await request.post('/user/orders', {
      addressId: addressId.value,
      items: items.value.map((item) => ({
        productId: item.productId || item.id,
        quantity: item.quantity
      }))
    })

    sessionStorage.removeItem('fengwu_checkout')

    const orderNos = (orders || [])
        .map((item) => item.orderNo || item.order_no)
        .filter(Boolean)

    await successDialog({
      title: '下单成功',
      message: orders.length > 1
          ? `已按店铺拆分为 ${orders.length} 笔订单，请在订单页完成模拟支付。`
          : '订单已创建，请在订单页完成模拟支付。',
      detail: orderNos.length
          ? `订单号：${orderNos.join('、')}`
          : `共 ${orders.length} 笔订单`,
      actions: [
        { text: '继续逛风物', value: 'stay' },
        { text: '去订单页支付', value: 'orders', primary: true }
      ]
    }).then((choice) => {
      if (choice === 'orders') {
        router.push('/orders')
      } else {
        router.push('/products')
      }
    })
  } catch (error) {
    toast(error.message)
  } finally {
    submitting.value = false
  }
}

onMounted(async () => {
  try {
    items.value = JSON.parse(
        sessionStorage.getItem('fengwu_checkout') || '[]'
    )

    if (items.value.length) {
      await loadAddresses()
    }
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <div class="container page-container">
    <div class="page-heading">
      <div>
        <span class="eyebrow">确认订单</span>
        <h1>留一笺收货信息</h1>
        <p>订单会保存商品和地址快照，不受后续修改影响。</p>
      </div>
    </div>

    <div v-if="loading" class="loading-block">
      正在核对订单
    </div>

    <div v-else-if="!items.length" class="empty-state">
      <h3>没有待结算的商品</h3>
      <p>请从购物篮选择商品，或从详情页立即购买。</p>
      <RouterLink to="/cart" class="ink-button">
        返回购物篮
      </RouterLink>
    </div>

    <div v-else class="checkout-layout">
      <div class="checkout-main">
        <section class="panel">
          <div class="panel-header">
            <h2>收货地址</h2>

            <button
                class="text-button"
                type="button"
                @click="showAddressForm = !showAddressForm"
            >
              {{ showAddressForm ? '收起' : '＋ 新增地址' }}
            </button>
          </div>

          <div class="panel-body">
            <div
                v-if="addresses.length"
                class="address-grid"
            >
              <label
                  v-for="address in addresses"
                  :key="address.id"
                  :class="{
                  selected: addressId === address.id
                }"
              >
                <input
                    v-model="addressId"
                    type="radio"
                    :value="address.id"
                />

                <div>
                  <strong>{{ address.receiver }}</strong>
                  <span>{{ address.phone }}</span>
                  <p>
                    {{ address.region }}
                    {{ address.detail }}
                  </p>
                </div>
              </label>
            </div>

            <form
                v-if="showAddressForm"
                class="form-grid"
                @submit.prevent="createAddress"
            >
              <div class="form-field">
                <label>收货人</label>
                <input v-model="addressForm.receiver" />
              </div>

              <div class="form-field">
                <label>手机号</label>
                <input v-model="addressForm.phone" />
              </div>

              <div class="form-field full">
                <label>所在地区</label>
                <input v-model="addressForm.region" />
              </div>

              <div class="form-field full">
                <label>详细地址</label>
                <input v-model="addressForm.detail" />
              </div>

              <label class="default-check full">
                <input
                    v-model="addressForm.isDefault"
                    type="checkbox"
                />
                设为默认地址
              </label>

              <div class="form-actions full">
                <button
                    class="outline-button"
                    type="submit"
                >
                  保存地址
                </button>
              </div>
            </form>
          </div>
        </section>

        <section class="panel">
          <div class="panel-header">
            <h2>商品清单</h2>
            <span>{{ items.length }} 种</span>
          </div>

          <div class="checkout-items">
            <article
                v-for="item in items"
                :key="item.id || item.productId"
                class="checkout-item"
            >
              <img :src="item.cover" :alt="item.name" />

              <div>
                <span>{{ item.shopName }}</span>
                <strong>{{ item.name }}</strong>
                <small>× {{ item.quantity }}</small>
              </div>

              <b>
                ¥{{ (
                  Number(item.price) * item.quantity
              ).toFixed(2) }}
              </b>
            </article>
          </div>
        </section>
      </div>

      <aside class="panel order-summary">
        <div class="panel-header">
          <h2>订单小计</h2>
        </div>

        <div class="panel-body">
          <div class="summary-row">
            <span>商品金额</span>
            <strong>¥{{ total.toFixed(2) }}</strong>
          </div>

          <div class="summary-row">
            <span>运费</span>
            <strong>¥0.00</strong>
          </div>

          <div class="pay-total">
            <span>应付合计</span>
            <strong>
              <small>¥</small>
              {{ total.toFixed(2) }}
            </strong>
          </div>

          <button
              class="ink-button"
              type="button"
              :disabled="submitting"
              @click="submitOrder"
          >
            {{ submitting ? '正在创建订单…' : '提交订单' }}
          </button>

          <p>提交后可在“我的订单”完成模拟支付。</p>
        </div>
      </aside>
    </div>
  </div>
</template>

<style scoped>
.checkout-layout {
  display: grid;
  grid-template-columns: 1fr 320px;
  gap: 22px;
  align-items: start;
}

.checkout-main {
  display: grid;
  gap: 20px;
}

.panel-header > span {
  color: var(--ink-soft);
  font-size: 11px;
}

.address-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 10px;
  margin-bottom: 16px;
}

.address-grid label {
  display: grid;
  grid-template-columns: 18px 1fr;
  gap: 10px;
  padding: 14px;
  border: 1px solid var(--line);
  cursor: pointer;
}

.address-grid label.selected {
  border-color: var(--red);
  background: rgba(159, 45, 34, 0.035);
}

.address-grid strong,
.address-grid span {
  display: block;
}

.address-grid span {
  margin-top: 4px;
  color: var(--ink-soft);
  font-size: 11px;
}

.address-grid p {
  margin: 6px 0 0;
  color: var(--ink-soft);
  font-size: 11px;
}

.default-check {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
}

.default-check input {
  width: auto;
  min-height: auto;
}

.checkout-items {
  padding: 0 22px;
}

.checkout-item {
  display: grid;
  grid-template-columns: 78px 1fr 100px;
  align-items: center;
  gap: 14px;
  padding: 16px 0;
  border-bottom: 1px solid var(--line);
}

.checkout-item:last-child {
  border-bottom: 0;
}

.checkout-item img {
  width: 78px;
  aspect-ratio: 1;
  object-fit: cover;
}

.checkout-item span,
.checkout-item strong,
.checkout-item small {
  display: block;
}

.checkout-item span,
.checkout-item small {
  color: var(--ink-soft);
  font-size: 10px;
}

.checkout-item strong {
  margin: 5px 0;
  font-family: var(--serif);
}

.checkout-item b {
  color: var(--red);
  text-align: right;
}

.order-summary {
  position: sticky;
  top: 120px;
}

.summary-row {
  display: flex;
  justify-content: space-between;
  padding: 8px 0;
  color: var(--ink-soft);
  font-size: 12px;
}

.pay-total {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  margin: 14px 0 20px;
  padding-top: 16px;
  border-top: 1px solid var(--line);
}

.pay-total strong {
  color: var(--red);
  font-family: var(--serif);
  font-size: 30px;
  font-weight: 500;
}

.pay-total small {
  font-family: var(--sans);
  font-size: 11px;
}

.order-summary .ink-button {
  width: 100%;
}

.order-summary p {
  color: var(--ink-soft);
  font-size: 10px;
  line-height: 1.7;
}

@media (max-width: 920px) {
  .checkout-layout {
    grid-template-columns: 1fr;
  }

  .order-summary {
    position: static;
  }
}

@media (max-width: 620px) {
  .address-grid {
    grid-template-columns: 1fr;
  }

  .checkout-items {
    padding: 0 16px;
  }

  .checkout-item {
    grid-template-columns: 64px 1fr;
  }

  .checkout-item img {
    width: 64px;
  }

  .checkout-item b {
    grid-column: 2;
    text-align: left;
  }
}
</style>