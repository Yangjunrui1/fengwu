<!-- 个人中心：资料修改、地址簿、收藏列表 -->
<script setup>
import { onMounted, reactive, ref } from 'vue'
import request from '../api/request'
import { useAuthStore } from '../stores/auth'
import { confirmDialog, toast } from '../utils/dialog'

const auth = useAuthStore()

const activeTab = ref('favorites')
const favorites = ref([])
const addresses = ref([])
const loading = ref(true)

const addressForm = reactive({
  receiver: '',
  phone: '',
  region: '河南省开封市龙亭区',
  detail: '',
  isDefault: false
})

async function loadData() {
  loading.value = true

  try {
    const [favoriteData, addressData] = await Promise.all([
      request.get('/user/favorites'),
      request.get('/user/addresses')
    ])

    favorites.value = favoriteData
    addresses.value = addressData
  } catch (error) {
    toast(error.message)
  } finally {
    loading.value = false
  }
}

async function removeFavorite(item) {
  try {
    await request.delete(
        `/user/favorites/${item.id}`
    )

    favorites.value = favorites.value.filter(
        (favorite) => favorite.id !== item.id
    )
  } catch (error) {
    toast(error.message)
  }
}

async function addToCart(item) {
  try {
    await request.post('/user/cart', {
      productId: item.id,
      quantity: 1
    })

    toast('已加入购物篮')
  } catch (error) {
    toast(error.message)
  }
}

async function saveAddress() {
  try {
    await request.post('/user/addresses', addressForm)

    Object.assign(addressForm, {
      receiver: '',
      phone: '',
      region: '河南省开封市龙亭区',
      detail: '',
      isDefault: false
    })

    addresses.value = await request.get(
        '/user/addresses'
    )

    toast('地址已保存')
  } catch (error) {
    toast(error.message)
  }
}

async function deleteAddress(item) {
  const confirmed = await confirmDialog({
    title: '删除地址',
    message: '删除后不影响历史订单，但需要重新填写。确定删除吗？',
    okText: '删除',
    cancelText: '保留',
    danger: true
  })

  if (!confirmed) {
    return
  }

  try {
    await request.delete(`/user/addresses/${item.id}`)

    addresses.value = await request.get(
        '/user/addresses'
    )
  } catch (error) {
    toast(error.message)
  }
}

onMounted(() => {
  auth.refresh()
  loadData()
})
</script>

<template>
  <div class="container page-container">
    <header class="account-header">
      <div class="avatar">
        {{ auth.user?.nickname?.slice(0, 1) }}
      </div>

      <div>
        <span class="eyebrow">我的风物簿</span>
        <h1>{{ auth.user?.nickname }}</h1>
        <p>
          @{{ auth.user?.username }} ·
          {{ auth.user?.role }}
        </p>
      </div>

      <div class="header-actions">
        <RouterLink to="/orders" class="outline-button">
          我的订单
        </RouterLink>

        <RouterLink
            v-if="auth.role === 'USER'"
            to="/merchant"
            class="ink-button"
        >
          申请成为商家
        </RouterLink>
      </div>
    </header>

    <div class="account-layout">
      <aside class="account-nav">
        <button
            :class="{ active: activeTab === 'favorites' }"
            type="button"
            @click="activeTab = 'favorites'"
        >
          我的收藏
        </button>

        <button
            :class="{ active: activeTab === 'addresses' }"
            type="button"
            @click="activeTab = 'addresses'"
        >
          收货地址
        </button>

        <button
            :class="{ active: activeTab === 'profile' }"
            type="button"
            @click="activeTab = 'profile'"
        >
          账号资料
        </button>
      </aside>

      <section class="panel">
        <div v-if="loading" class="loading-block">
          正在加载个人数据
        </div>

        <template v-else-if="activeTab === 'favorites'">
          <div class="panel-header">
            <h2>我的收藏</h2>
            <span>{{ favorites.length }} 件</span>
          </div>

          <div
              v-if="favorites.length"
              class="favorite-grid"
          >
            <article
                v-for="item in favorites"
                :key="item.id"
                class="favorite-card"
            >
              <RouterLink :to="`/products/${item.id}`">
                <img :src="item.cover" :alt="item.name" />
              </RouterLink>

              <div>
                <span>{{ item.shopName }}</span>
                <RouterLink :to="`/products/${item.id}`">
                  {{ item.name }}
                </RouterLink>
                <strong>
                  ¥{{ Number(item.price).toFixed(2) }}
                </strong>

                <div class="favorite-actions">
                  <button
                      class="ink-button small"
                      type="button"
                      @click="addToCart(item)"
                  >
                    加入购物篮
                  </button>

                  <button
                      class="text-button"
                      type="button"
                      @click="removeFavorite(item)"
                  >
                    取消收藏
                  </button>
                </div>
              </div>
            </article>
          </div>

          <div v-else class="empty-state">
            <h3>还没有收藏</h3>
            <p>遇到喜欢的风物，点击收藏即可收进这里。</p>
            <RouterLink to="/products" class="ink-button">
              去市集看看
            </RouterLink>
          </div>
        </template>

        <template v-else-if="activeTab === 'addresses'">
          <div class="panel-header">
            <h2>收货地址</h2>
          </div>

          <div class="panel-body address-layout">
            <div class="address-list">
              <article
                  v-for="address in addresses"
                  :key="address.id"
              >
                <div>
                  <strong>{{ address.receiver }}</strong>
                  <span>{{ address.phone }}</span>
                  <p>
                    {{ address.region }}
                    {{ address.detail }}
                  </p>
                </div>

                <button
                    class="text-button danger"
                    type="button"
                    @click="deleteAddress(address)"
                >
                  删除
                </button>
              </article>

              <div
                  v-if="!addresses.length"
                  class="notice"
              >
                暂无收货地址，请在右侧添加。
              </div>
            </div>

            <form
                class="form-grid address-form"
                @submit.prevent="saveAddress"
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

              <label class="default-address full">
                <input
                    v-model="addressForm.isDefault"
                    type="checkbox"
                />
                设为默认地址
              </label>

              <div class="form-actions full">
                <button class="ink-button" type="submit">
                  保存地址
                </button>
              </div>
            </form>
          </div>
        </template>

        <template v-else>
          <div class="panel-header">
            <h2>账号资料</h2>
          </div>

          <div class="profile-grid">
            <div>
              <span>用户名</span>
              <strong>{{ auth.user?.username }}</strong>
            </div>
            <div>
              <span>昵称</span>
              <strong>{{ auth.user?.nickname }}</strong>
            </div>
            <div>
              <span>手机号</span>
              <strong>{{ auth.user?.phone || '未填写' }}</strong>
            </div>
            <div>
              <span>账号角色</span>
              <strong>{{ auth.user?.role }}</strong>
            </div>
            <div>
              <span>账号状态</span>
              <strong>{{ auth.user?.status }}</strong>
            </div>
          </div>
        </template>
      </section>
    </div>
  </div>
</template>

<style scoped>
.account-header {
  display: flex;
  align-items: center;
  gap: 22px;
  padding: 30px 36px;
  color: #f2e8d8;
  background: #2c3a31;
}

.avatar {
  width: 76px;
  height: 76px;
  display: grid;
  place-items: center;
  color: #36473c;
  background: #dfc08d;
  border-radius: 50%;
  font-family: var(--serif);
  font-size: 30px;
}

.account-header .eyebrow {
  color: #ddbd87;
}

.account-header h1 {
  margin: 0;
  font-family: var(--serif);
  font-size: 34px;
  font-weight: 500;
}

.account-header p {
  margin: 4px 0 0;
  color: #c5c1b7;
  font-size: 11px;
}

.header-actions {
  display: flex;
  gap: 9px;
  margin-left: auto;
}

.header-actions .outline-button {
  color: #f0e5d3;
  border-color: rgba(255, 255, 255, 0.36);
}

.account-layout {
  display: grid;
  grid-template-columns: 190px 1fr;
  gap: 20px;
  margin-top: 22px;
}

.account-nav {
  display: grid;
  align-content: start;
  border: 1px solid var(--line);
  background: var(--surface);
}

.account-nav button {
  padding: 15px 17px;
  color: var(--ink-soft);
  text-align: left;
  border: 0;
  border-bottom: 1px solid var(--line);
  background: transparent;
  cursor: pointer;
}

.account-nav button.active {
  color: var(--red);
  background: rgba(159, 45, 34, 0.045);
  font-weight: 600;
}

.panel-header > span {
  color: var(--ink-soft);
  font-size: 11px;
}

.favorite-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 14px;
  padding: 18px;
}

.favorite-card {
  display: grid;
  grid-template-columns: 110px 1fr;
  gap: 14px;
  padding: 11px;
  border: 1px solid var(--line);
}

.favorite-card img {
  width: 110px;
  aspect-ratio: 1;
  object-fit: cover;
}

.favorite-card span,
.favorite-card a,
.favorite-card strong {
  display: block;
}

.favorite-card span {
  color: var(--ink-soft);
  font-size: 10px;
}

.favorite-card a {
  margin: 5px 0 7px;
  font-family: var(--serif);
  text-decoration: none;
}

.favorite-card strong {
  color: var(--red);
  font-family: var(--serif);
}

.favorite-actions {
  display: flex;
  gap: 8px;
  margin-top: 12px;
}

.address-layout {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 26px;
}

.address-list {
  display: grid;
  align-content: start;
  gap: 11px;
}

.address-list article {
  display: flex;
  justify-content: space-between;
  gap: 14px;
  padding: 15px;
  border: 1px solid var(--line);
}

.address-list span {
  margin-left: 10px;
  color: var(--ink-soft);
  font-size: 11px;
}

.address-list p {
  margin: 7px 0 0;
  color: var(--ink-soft);
  font-size: 11px;
}

.danger {
  color: var(--red);
}

.default-address {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
}

.default-address input {
  width: auto;
  min-height: auto;
}

.profile-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  padding: 8px 22px 22px;
}

.profile-grid > div {
  padding: 17px 0;
  border-bottom: 1px solid var(--line);
}

.profile-grid > div:nth-child(odd) {
  border-right: 1px solid var(--line);
}

.profile-grid > div:nth-child(even) {
  padding-left: 22px;
}

.profile-grid span,
.profile-grid strong {
  display: block;
}

.profile-grid span {
  color: var(--ink-soft);
  font-size: 10px;
}

.profile-grid strong {
  margin-top: 6px;
  font-family: var(--serif);
  font-weight: 500;
}

@media (max-width: 840px) {
  .account-layout {
    grid-template-columns: 1fr;
  }

  .account-nav {
    grid-template-columns: repeat(3, 1fr);
  }

  .account-nav button {
    border-right: 1px solid var(--line);
    border-bottom: 0;
    text-align: center;
  }

  .address-layout,
  .favorite-grid {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 600px) {
  .account-header {
    flex-wrap: wrap;
    padding: 24px;
  }

  .header-actions {
    width: 100%;
    margin-left: 0;
  }
}
</style>