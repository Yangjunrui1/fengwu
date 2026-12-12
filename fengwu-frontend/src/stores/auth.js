// Pinia 登录态：token/user 持久化，登录、退出、刷新用户信息
import { defineStore } from 'pinia'
import { computed, ref } from 'vue'
import { api } from '../api/request'

export const useAuthStore = defineStore('auth', () => {
    const token = ref(
        localStorage.getItem('fengwu_token') || ''
    )

    const user = ref(
        JSON.parse(
            localStorage.getItem('fengwu_user') || 'null'
        )
    )

    const isLoggedIn = computed(
        () => Boolean(token.value && user.value)
    )

    const role = computed(
        () => user.value?.role || ''
    )

    function persist(data) {
        token.value = data.token
        user.value = data.user

        localStorage.setItem(
            'fengwu_token',
            data.token
        )

        localStorage.setItem(
            'fengwu_user',
            JSON.stringify(data.user)
        )
    }

    async function login(payload) {
        const data = await api.login(payload)
        persist(data)
        return data.user
    }

    async function register(payload) {
        await api.register(payload)

        const data = await api.login({
            username: payload.username,
            password: payload.password
        })

        persist(data)
        return data.user
    }

    async function refresh() {
        if (!token.value) {
            return null
        }

        try {
            const data = await api.me()
            user.value = data

            localStorage.setItem(
                'fengwu_user',
                JSON.stringify(data)
            )

            return data
        } catch {
            logout()
            return null
        }
    }

    function logout() {
        token.value = ''
        user.value = null

        localStorage.removeItem('fengwu_token')
        localStorage.removeItem('fengwu_user')
    }

    return {
        token,
        user,
        isLoggedIn,
        role,
        login,
        register,
        refresh,
        logout
    }
})