<!-- 购物车：勾选、改数量、删除、合计小票与去结算 -->
<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import request from '../api/request'
import { confirmDialog, toast } from '../utils/dialog'

const router = useRouter()
const items = ref([])
const loading = ref(true)
const busyId = ref(null)

const selectedItems = computed(() =>
    items.value.filter((item) => item.selected)
)

const selectedTotal = computed(() =>
    selectedItems.value.reduce(
        (sum, item) =>
            sum + Number(item.price) * item.quantity,
        0
    )
)

const allSelected = computed(
    () =>
        items.value.length > 0 &&
        items.value.every((item) => item.selected)
)

async function loadCart() {
  loading.value = true

  try {
    items.value = await request.get('/user/cart')
  } catch (error) {
    toast(error.message)
  } finally {
    loading.value = false
  }
}

async function updateItem(item, changes) {
  busyId.value = item.id

  try {
    await request.put(`/user/cart/${item.id}`, {
      quantity: changes.quantity ?? item.quantity,
      selected: changes.selected ?? item.selected
    })

    await loadCart()
  } catch (error) {
    toast(error.message)
  } finally {
    busyId.value = null
  }
}

async function changeQuantity(item, delta) {
  const quantity = item.quantity + delta

  if (quantity < 1 || quantity > item.stock) {
    return
  }

  await updateItem(item, { quantity })
}

async function removeItem(item) {
  const confirmed = await confirmDialog({
    title: '移出购物篮',
    message: `确定要移除“${item.name}”吗？`,
    okText: '移除',
    cancelText: '再想想',
    danger: true
  })

  if (!confirmed) {
    return
  }

  try {
    await request.delete(`/user/cart/${item.id}`)
    await loadCart()
  } catch (error) {
    toast(error.message)
  }
}

async function toggleAll() {
  const selected = !allSelected.value

  try {
    await Promise.all(
        items.value.map((item) =>
            request.put(`/user/cart/${item.id}`, {
              quantity: item.quantity,
              selected
            })
        )
    )

    await loadCart()
  } catch (error) {
    toast(error.message)
  }
}

function checkout() {
  if (!selectedItems.value.length) {
    toast('请先选择要结算的商品')
    return
  }

  sessionStorage.setItem(
      'fengwu_checkout',
      JSON.stringify(selectedItems.value)
  )

  router.push('/checkout')
}

onMounted(loadCart)
</script>

<template>
  <div class="container page-container">
    <div class="page-heading">
      <div>
        <span class="eyebrow">购物篮</span>
        <h1>把喜欢的一并带走</h1>
        <p>下单前会再次校验商品状态与实时库存。</p>
      </div>

      <RouterLink to="/products" class="outline-button">
        继续逛市集
      </RouterLink>
    </div>

    <div v-if="loading" class="loading-block">
      正在整理购物篮
    </div>

    <div v-else-if="!items.length" class="empty-state">
      <h3>购物篮还是空的</h3>
      <p>去市集里找一件带着开封故事的小物吧。</p>
      <RouterLink to="/products" class="ink-button">
        去风物市集逛逛
      </RouterLink>
    </div>

    <div v-else class="cart-layout">
      <section class="panel">
        <div class="cart-head">
          <label>
            <input
                type="checkbox"
                :checked="allSelected"
                @change="toggleAll"
            />
            全选
          </label>

          <span>{{ items.length }} 种风物</span>
        </div>

        <article
            v-for="item in items"
            :key="item.id"
            class="cart-item"
        >
          <input
              type="checkbox"
              :checked="item.selected"
              @change="
              updateItem(item, {
                selected: !item.selected
              })
            "
          />

          <RouterLink :to="`/products/${item.productId}`">
            <img :src="item.cover" :alt="item.name" />
          </RouterLink>

          <div class="cart-copy">
            <span>{{ item.shopName }}</span>
            <RouterLink :to="`/products/${item.productId}`">
              {{ item.name }}
            </RouterLink>
            <p>{{ item.subtitle }}</p>
          </div>

          <div class="quantity-control">
            <button
                :disabled="
                busyId === item.id || item.quantity <= 1
              "
                type="button"
                @click="changeQuantity(item, -1)"
            >
              −
            </button>

            <span>{{ item.quantity }}</span>

            <button
                :disabled="
                busyId === item.id ||
                item.quantity >= item.stock
              "
                type="button"
                @click="changeQuantity(item, 1)"
            >
              ＋
            </button>
          </div>

          <strong class="line-price">
            ¥{{ (
              Number(item.price) * item.quantity
          ).toFixed(2) }}
          </strong>

          <button
              class="text-button danger"
              type="button"
              @click="removeItem(item)"
          >
            移除
          </button>
        </article>
      </section>

      <aside class="summary">
        <span class="summary-label">结算小笺</span>
        <h2>购物篮合计</h2>

        <div>
          <span>已选商品</span>
          <strong>
            {{
              selectedItems.reduce(
                  (sum, item) => sum + item.quantity,
                  0
              )
            }}
            件
          </strong>
        </div>

        <div>
          <span>商品金额</span>
          <strong>¥{{ selectedTotal.toFixed(2) }}</strong>
        </div>

        <div>
          <span>运费</span>
          <strong>¥0.00</strong>
        </div>

        <div class="total">
          <span>合计</span>
          <strong>
            <small>¥</small>
            {{ selectedTotal.toFixed(2) }}
          </strong>
        </div>

        <button
            class="ink-button"
            type="button"
            :disabled="!selectedItems.length"
            @click="checkout"
        >
          去确认订单
        </button>

        <p>本平台为课程模拟交易，不接入真实支付渠道。</p>
      </aside>
    </div>
  </div>
</template>

<style scoped>
.cart-layout {
  display: grid;
  grid-template-columns: 1fr 310px;
  gap: 22px;
  align-items: start;
}

.cart-head {
  display: flex;
  justify-content: space-between;
  padding: 15px 18px;
  color: var(--ink-soft);
  border-bottom: 1px solid var(--line);
  font-size: 12px;
}

.cart-head label {
  display: flex;
  align-items: center;
  gap: 8px;
}

.cart-item {
  display: grid;
  grid-template-columns: 18px 92px 1fr 105px 90px 44px;
  align-items: center;
  gap: 14px;
  padding: 18px;
  border-bottom: 1px solid var(--line);
}

.cart-item:last-child {
  border-bottom: 0;
}

.cart-item img {
  width: 92px;
  aspect-ratio: 1;
  object-fit: cover;
}

.cart-copy > span {
  color: var(--ink-soft);
  font-size: 10px;
}

.cart-copy > a {
  display: block;
  margin: 5px 0;
  font-family: var(--serif);
  font-weight: 600;
  text-decoration: none;
}

.cart-copy p {
  margin: 0;
  color: var(--ink-soft);
  font-size: 11px;
}

.quantity-control {
  display: flex;
  align-items: center;
  justify-content: space-between;
  border: 1px solid var(--line);
}

.quantity-control button {
  width: 30px;
  height: 32px;
  border: 0;
  background: transparent;
  cursor: pointer;
}

.quantity-control span {
  width: 28px;
  text-align: center;
}

.line-price {
  color: var(--red);
  font-family: var(--serif);
  text-align: right;
}

.danger {
  color: var(--red);
}

.summary {
  position: sticky;
  top: 120px;
  padding: 26px;
  color: #f0e5d5;
  background: #303a32;
}

.summary-label {
  color: #d9b77c;
  font-size: 11px;
  letter-spacing: 0.14em;
}

.summary h2 {
  margin: 6px 0 22px;
  font-family: var(--serif);
  font-size: 27px;
  font-weight: 500;
}

.summary > div {
  display: flex;
  justify-content: space-between;
  padding: 9px 0;
  color: #c8c1b5;
  font-size: 12px;
}

.summary > div strong {
  color: #eadbc6;
}

.summary .total {
  align-items: flex-end;
  margin-top: 12px;
  padding: 16px 0;
  border-top: 1px solid rgba(255, 255, 255, 0.12);
}

.summary .total strong {
  color: #f1c888;
  font-family: var(--serif);
  font-size: 28px;
  font-weight: 500;
}

.summary .total small {
  font-family: var(--sans);
  font-size: 11px;
}

.summary .ink-button {
  width: 100%;
  color: #302d26;
  background: #dec08d;
}

.summary p {
  color: #989084;
  font-size: 10px;
  line-height: 1.7;
}

@media (max-width: 960px) {
  .cart-layout {
    grid-template-columns: 1fr;
  }

  .summary {
    position: static;
  }
}

@media (max-width: 700px) {
  .cart-item {
    grid-template-columns: 18px 72px 1fr;
    align-items: start;
  }

  .cart-item img {
    width: 72px;
  }

  .quantity-control {
    grid-column: 3;
    width: 105px;
  }

  .line-price {
    grid-column: 3;
    text-align: left;
  }

  .cart-item > .text-button {
    grid-column: 3;
    width: max-content;
  }
}
</style>