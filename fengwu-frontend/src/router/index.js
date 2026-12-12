// 路由表与守卫：登录校验、角色校验、标题滚动行为
import { createRouter, createWebHistory } from 'vue-router'

import HomeView from '../views/HomeView.vue'
import ProductsView from '../views/ProductsView.vue'
import ProductDetailView from '../views/ProductDetailView.vue'
import AuthView from '../views/AuthView.vue'
import CartView from '../views/CartView.vue'
import CheckoutView from '../views/CheckoutView.vue'
import OrdersView from '../views/OrdersView.vue'
import AccountView from '../views/AccountView.vue'
import MerchantView from '../views/MerchantView.vue'
import AdminView from '../views/AdminView.vue'

const router = createRouter({
    history: createWebHistory(),
    scrollBehavior: () => ({ top: 0 }),
    routes: [
        {
            path: '/',
            name: 'home',
            component: HomeView
        },
        {
            path: '/products',
            name: 'products',
            component: ProductsView
        },
        {
            path: '/products/:id',
            name: 'product-detail',
            component: ProductDetailView
        },
        {
            path: '/auth',
            name: 'auth',
            component: AuthView
        },
        {
            path: '/cart',
            name: 'cart',
            component: CartView,
            meta: {
                requiresAuth: true
            }
        },
        {
            path: '/checkout',
            name: 'checkout',
            component: CheckoutView,
            meta: {
                requiresAuth: true
            }
        },
        {
            path: '/orders',
            name: 'orders',
            component: OrdersView,
            meta: {
                requiresAuth: true
            }
        },
        {
            path: '/account',
            name: 'account',
            component: AccountView,
            meta: {
                requiresAuth: true
            }
        },
        {
            path: '/merchant',
            name: 'merchant',
            component: MerchantView,
            meta: {
                requiresAuth: true,
                roles: ['USER', 'MERCHANT']
            }
        },
        {
            path: '/admin',
            name: 'admin',
            component: AdminView,
            meta: {
                requiresAuth: true,
                roles: ['ADMIN']
            }
        },
        {
            path: '/:pathMatch(.*)*',
            redirect: '/'
        }
    ]
})

router.beforeEach((to) => {
    const token = localStorage.getItem('fengwu_token')
    const user = JSON.parse(
        localStorage.getItem('fengwu_user') || 'null'
    )

    if (to.meta.requiresAuth && !token) {
        return {
            name: 'auth',
            query: {
                redirect: to.fullPath
            }
        }
    }

    if (
        to.meta.roles &&
        user &&
        !to.meta.roles.includes(user.role)
    ) {
        return user.role === 'ADMIN'
            ? { name: 'admin' }
            : { name: 'home' }
    }

    if (to.name === 'auth' && token) {
        return user?.role === 'ADMIN'
            ? { name: 'admin' }
            : { name: 'home' }
    }
})

export default router