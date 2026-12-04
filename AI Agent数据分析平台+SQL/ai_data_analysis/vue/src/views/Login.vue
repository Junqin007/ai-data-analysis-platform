<template>
  <div class="auth-page">
    <div class="auth-shell">
      <div class="auth-panel">
        <div class="brand-row">
          <div class="brand-mark">AI</div>
          <div>
            <div class="brand-name">Agent 数据分析平台</div>
            <div class="brand-subtitle">自然语言分析 · 自动生成图表 · 沉淀分析报告</div>
          </div>
        </div>
        <div class="signal-board">
          <div class="signal-item">
            <span>01</span>
            <strong>识别分析意图</strong>
            <p>判断趋势、排行、占比、对比和异常分析需求。</p>
          </div>
          <div class="signal-item">
            <span>02</span>
            <strong>生成查询计划</strong>
            <p>把业务问题拆解为可执行的数据分析步骤。</p>
          </div>
          <div class="signal-item">
            <span>03</span>
            <strong>输出洞察报告</strong>
            <p>结合表格、图表和 AI 解读形成分析结论。</p>
          </div>
        </div>
      </div>

      <div class="auth-card">
        <div class="form-title">
          <h2>登录工作台</h2>
          <p>进入数据分析 Agent 控制台</p>
        </div>
        <el-form ref="formRef" :model="data.form" :rules="data.rules" class="auth-form">
          <el-form-item prop="username">
            <el-input v-model="data.form.username" placeholder="请输入账号" size="large" :prefix-icon="User"/>
          </el-form-item>
          <el-form-item prop="password">
            <el-input v-model="data.form.password" type="password" placeholder="请输入密码" size="large" show-password :prefix-icon="Lock" @keyup.enter="login"/>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" size="large" style="width: 100%" @click="login" :loading="data.loading">登录</el-button>
          </el-form-item>
        </el-form>
        <div class="auth-footer">
          <span>还没有账号？</span>
          <a href="/register">立即注册</a>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { reactive, ref } from "vue";
import { User, Lock } from "@element-plus/icons-vue";
import request from "@/utils/request.js";
import { ElMessage } from "element-plus";
import router from "@/router/index.js";

const data = reactive({
  form: {},
  rules: {
    username: [
      { required: true, message: '请输入账号', trigger: 'blur' }
    ],
    password: [
      { required: true, message: '请输入密码', trigger: 'blur' }
    ]
  },
  loading: false
})

const formRef = ref()

const login = () => {
  formRef.value.validate(valid => {
    if (valid) {
      data.loading = true
      request.post('/user/login', data.form).then(res => {
        if (res.code === '200') {
          ElMessage.success('登录成功')
          localStorage.setItem('sys-user', JSON.stringify(res.data))
          setTimeout(() => {
            location.href = '/manager/home'
          }, 500)
        } else {
          ElMessage.error(res.msg)
        }
      }).finally(() => {
        data.loading = false
      })
    }
  })
}
</script>

<style scoped>
.auth-page {
  height: 100vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background:
      linear-gradient(90deg, rgba(15, 23, 42, .04) 1px, transparent 1px),
      linear-gradient(180deg, rgba(15, 23, 42, .04) 1px, transparent 1px),
      #f4f7fb;
  background-size: 28px 28px;
  padding: 32px;
}

.auth-shell {
  width: 960px;
  min-height: 560px;
  display: grid;
  grid-template-columns: 1.1fr .9fr;
  background: #ffffff;
  border: 1px solid #dbe3ee;
  box-shadow: 0 22px 60px rgba(15, 23, 42, .12);
}

.auth-panel {
  background: #102033;
  color: #ffffff;
  padding: 48px;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
}

.brand-row {
  display: flex;
  gap: 16px;
  align-items: center;
}

.brand-mark {
  width: 52px;
  height: 52px;
  border-radius: 8px;
  background: #22c55e;
  color: #062013;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 800;
  font-size: 20px;
}

.brand-name {
  font-size: 26px;
  font-weight: 700;
}

.brand-subtitle {
  margin-top: 8px;
  color: #b9c7d6;
  font-size: 14px;
}

.signal-board {
  display: grid;
  gap: 14px;
}

.signal-item {
  border: 1px solid rgba(255, 255, 255, .14);
  background: rgba(255, 255, 255, .05);
  padding: 18px;
  border-radius: 8px;
}

.signal-item span {
  color: #22c55e;
  font-weight: 700;
}

.signal-item strong {
  display: block;
  margin-top: 8px;
  font-size: 17px;
}

.signal-item p {
  margin: 8px 0 0;
  color: #b9c7d6;
  line-height: 1.7;
}

.auth-card {
  padding: 64px 48px;
  display: flex;
  flex-direction: column;
  justify-content: center;
}

.form-title {
  margin-bottom: 34px;
}

.form-title h2 {
  font-size: 28px;
  color: #0f172a;
  margin: 0 0 10px;
}

.form-title p {
  color: #64748b;
  margin: 0;
}

.auth-form :deep(.el-form-item) {
  margin-bottom: 24px;
}

.auth-form :deep(.el-input__wrapper) {
  border-radius: 8px;
  padding: 8px 14px;
}

.auth-form :deep(.el-button--primary) {
  background: #0f766e;
  border-color: #0f766e;
  border-radius: 8px;
  font-weight: 700;
  font-size: 16px;
  height: 48px;
}

.auth-form :deep(.el-button--primary:hover) {
  background: #0d9488;
  border-color: #0d9488;
}

.auth-footer {
  text-align: center;
  color: #64748b;
  font-size: 14px;
}

.auth-footer a {
  color: #0f766e;
  text-decoration: none;
  margin-left: 8px;
  font-weight: 700;
}

.auth-footer a:hover {
  text-decoration: underline;
}
</style>
