<!-- 页脚：品牌、分类导航、个人服务、课程说明与版权 -->
<template>
  <footer class="site-footer">
    <div class="container footer-grid">
      <div>
        <div class="footer-brand">
          <span class="brand-seal">汴</span>
          汴京风物集
        </div>

        <p>
          一座城的宋韵与烟火，通过一针、一版、一盏茶被重新看见。
        </p>
      </div>

      <div>
        <h4>风物市集</h4>
        <RouterLink to="/products">全部商品</RouterLink>
        <RouterLink
            :to="{
            name: 'products',
            query: { categoryId: 1 }
          }"
        >
          非遗工艺
        </RouterLink>
        <RouterLink
            :to="{
            name: 'products',
            query: { categoryId: 3 }
          }"
        >
          传统糕点
        </RouterLink>
      </div>

      <div>
        <h4>个人服务</h4>
        <RouterLink to="/orders">我的订单</RouterLink>
        <RouterLink to="/account">个人中心</RouterLink>
        <RouterLink to="/merchant">商家入驻</RouterLink>
      </div>

      <div>
        <h4>课程说明</h4>
        <p>
          Spring Boot + Vue 前后端分离实习项目。
        </p>
        <p>
          支付、物流和商家数据均为模拟数据。
        </p>
      </div>
    </div>

    <div class="container footer-bottom">
      <span>
        © 2026 汴京风物集 · 开封特色产品交易平台
      </span>
      <span>课程演示数据，不构成真实交易</span>
    </div>
  </footer>
</template>

<style scoped>
.site-footer {
  margin-top: 80px;
  color: #e9dfcf;
  background: #25261f;
}

.container {
  width: min(1220px, calc(100% - 40px));
  margin: 0 auto;
}

.footer-grid {
  display: grid;
  grid-template-columns: 2fr 1fr 1fr 1.4fr;
  gap: 44px;
  padding: 58px 0 42px;
}

.footer-brand {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 18px;
  color: #f7ead5;
  font-family: "Songti SC", serif;
  font-size: 20px;
  letter-spacing: 0.08em;
}

.brand-seal {
  width: 32px;
  height: 32px;
  display: grid;
  place-items: center;
  color: #fff5e7;
  background: #9f2d22;
  font-size: 16px;
}

.footer-grid h4 {
  margin: 0 0 16px;
  color: #f4e5cf;
  font-family: "Songti SC", serif;
  font-size: 16px;
}

.footer-grid a {
  display: block;
  margin: 10px 0;
  color: #b8aea0;
  font-size: 13px;
  text-decoration: none;
}

.footer-grid a:hover {
  color: #e4bf88;
}

.footer-grid p {
  max-width: 380px;
  margin: 10px 0;
  color: #a79d90;
  font-size: 13px;
  line-height: 1.75;
}

.footer-bottom {
  display: flex;
  justify-content: space-between;
  gap: 20px;
  padding: 20px 0 28px;
  color: #81796f;
  border-top: 1px solid rgba(255, 255, 255, 0.08);
  font-size: 11px;
}

@media (max-width: 760px) {
  .footer-grid {
    grid-template-columns: 1fr 1fr;
    gap: 28px;
  }

  .footer-bottom {
    display: block;
  }

  .footer-bottom span {
    display: block;
    margin: 6px 0;
  }
}

@media (max-width: 480px) {
  .footer-grid {
    grid-template-columns: 1fr;
  }
}
</style>