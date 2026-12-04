<template>
  <div class="auth-page">
    <div class="auth-shell">
      <div class="auth-card">
        <div class="form-title">
          <h2>创建分析账号</h2>
          <p>注册后进入 AI Agent 数据分析工作台</p>
        </div>

        <el-form ref="formRef" :model="data.form" :rules="data.rules" class="auth-form">
          <el-form-item prop="username">
            <el-input
                v-model="data.form.username"
                placeholder="请输入账号"
                size="large"
                :prefix-icon="User"
            />
          </el-form-item>
          <el-form-item prop="password">
            <el-input
                v-model="data.form.password"
                type="password"
                placeholder="请输入密码"
                size="large"
                show-password
                :prefix-icon="Lock"
            />
          </el-form-item>
          <el-form-item prop="confirmPassword">
            <el-input
                v-model="data.form.confirmPassword"
                type="password"
                placeholder="请确认密码"
                size="large"
                show-password
                :prefix-icon="Lock"
                @keyup.enter="register"
            />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" size="large" style="width: 100%" @click="register" :loading="data.loading">
              注册
            </el-button>
          </el-form-item>
        </el-form>

        <div class="auth-footer">
          <span>已有账号？</span>
          <a href="/login">立即登录</a>
        </div>
      </div>

      <div class="auth-panel">
        <div class="brand-row">
          <div class="brand-mark">BI</div>
          <div>
            <div class="brand-name">AI Agent 数据分析</div>
            <div class="brand-subtitle">从业务问题到分析报告的一站式智能链路</div>
          </div>
        </div>
        <div class="metric-preview">
          <div class="metric-line">
            <span>分析计划</span>
            <strong>4 步</strong>
          </div>
          <div class="metric-line">
            <span>SQL 校验</span>
            <strong>只读安全</strong>
          </div>
          <div class="metric-line">
            <span>输出结果</span>
            <strong>图表 + 报告</strong>
          </div>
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

const validatePass = (rule, value, callback) => {
  if (!value) {
    callback(new Error('请确认密码'))
  } else {
    if (value !== data.form.password) {
      callback(new Error("确认密码与密码不一致!"))
    }
    callback()
  }
}

const data = reactive({
  form: { },
  rules: {
    username: [
      { required: true, message: '请输入账号', trigger: 'blur' }
    ],
    password: [
      { required: true, message: '请输入密码', trigger: 'blur' }
    ],
    confirmPassword: [
      { validator: validatePass, trigger: 'blur' }
    ]
  },
  loading: false
})

const formRef = ref()

const register = () => {
  formRef.value.validate(valid => {
    if (valid) {
      data.loading = true
      request.post('/user/register', data.form).then(res => {
        if (res.code === '200') {
          ElMessage.success('注册成功')
          setTimeout(() => {
            location.href = '/login'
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
  background: #eef3f8;
  padding: 32px;
}

.auth-shell {
  width: 960px;
  min-height: 560px;
  display: grid;
  grid-template-columns: .9fr 1.1fr;
  background: #ffffff;
  border: 1px solid #dbe3ee;
  box-shadow: 0 22px 60px rgba(15, 23, 42, .12);
}

.auth-card {
  padding: 64px 48px;
  display: flex;
  flex-direction: column;
  justify-content: center;
}

.auth-panel {
  background: #0f172a;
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
  background: #f59e0b;
  color: #1f1300;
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
  color: #cbd5e1;
  font-size: 14px;
}

.metric-preview {
  display: grid;
  gap: 14px;
}

.metric-line {
  display: flex;
  justify-content: space-between;
  align-items: center;
  border-bottom: 1px solid rgba(255, 255, 255, .14);
  padding: 18px 0;
}

.metric-line span {
  color: #cbd5e1;
}

.metric-line strong {
  color: #fbbf24;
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
</style>
