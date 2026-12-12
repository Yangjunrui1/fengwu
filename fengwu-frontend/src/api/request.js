// Axios 封装：统一 baseURL、附加 token、解包响应、401 自动登出
import axios from 'axios'

const request = axios.create({
    baseURL: '/api',
    timeout: 12000
})

request.interceptors.request.use((config) => {
    const token = localStorage.getItem('fengwu_token')

    if (token) {
        config.headers.Authorization = `Bearer ${token}`
    }

    return config
})

request.interceptors.response.use(
    (response) => {
        const payload = response.data

        if (payload && payload.code !== 200) {
            return Promise.reject(
                new Error(payload.message || '请求未完成')
            )
        }

        return payload?.data
    },
    (error) => {
        const status = error.response?.status
        const message =
            error.response?.data?.message ||
            error.message ||
            '网络连接失败'

        if (status === 401) {
            localStorage.removeItem('fengwu_token')
            localStorage.removeItem('fengwu_user')
            window.dispatchEvent(
                new CustomEvent('fengwu:unauthorized')
            )
        }

        return Promise.reject(new Error(message))
    }
)

export const api = {
    login: (data) => request.post('/auth/login', data),
    register: (data) => request.post('/auth/register', data),
    me: () => request.get('/user/me')
}

export default request