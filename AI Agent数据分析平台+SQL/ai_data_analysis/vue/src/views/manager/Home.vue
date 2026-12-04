<template>
  <div class="home-page">
    <div class="hero-card">
      <div>
        <p class="eyebrow">AI DATA AGENT</p>
        <h1>{{ data.user?.name }}，欢迎进入数据分析工作台</h1>
        <p class="summary">在这里配置数据集、字段语义、指标口径和 Prompt 模板，让 Agent 能够把业务问题拆解成可执行的数据分析过程。</p>
      </div>
      <div class="status-box">
        <span>当前阶段</span>
        <strong>基础能力</strong>
      </div>
    </div>

    <div class="quick-grid">
      <div class="quick-card">
        <span>01</span>
        <strong>数据集管理</strong>
        <p>维护可分析的业务数据范围。</p>
      </div>
      <div class="quick-card">
        <span>02</span>
        <strong>字段语义</strong>
        <p>补充字段中文名、类型和业务含义。</p>
      </div>
      <div class="quick-card">
        <span>03</span>
        <strong>Agent 分析</strong>
        <p>识别意图、生成计划、查询数据并输出报告。</p>
      </div>
    </div>
  </div>
</template>

<script setup>

import {reactive} from "vue";

const data = reactive({
  user: JSON.parse(localStorage.getItem('sys-user') || '{}')
})

</script>

<style scoped>
.home-page {
  display: grid;
  gap: 16px;
}

.hero-card {
  display: flex;
  justify-content: space-between;
  gap: 24px;
  background: #102033;
  color: #fff;
  border-radius: 8px;
  padding: 28px;
}

.eyebrow {
  margin: 0 0 10px;
  color: #22c55e;
  font-weight: 700;
}

.hero-card h1 {
  margin: 0;
  font-size: 28px;
  font-weight: 700;
}

.summary {
  margin: 12px 0 0;
  max-width: 680px;
  color: #cbd5e1;
  line-height: 1.8;
}

.status-box {
  width: 150px;
  height: 90px;
  border-radius: 8px;
  background: rgba(255, 255, 255, .08);
  border: 1px solid rgba(255, 255, 255, .16);
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: center;
  flex-shrink: 0;
}

.status-box span {
  color: #cbd5e1;
}

.status-box strong {
  margin-top: 8px;
  color: #22c55e;
  font-size: 18px;
}

.quick-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 16px;
}

.quick-card {
  background: #fff;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  padding: 20px;
}

.quick-card span {
  color: #0f766e;
  font-weight: 700;
}

.quick-card strong {
  display: block;
  margin-top: 10px;
  color: #0f172a;
  font-size: 18px;
}

.quick-card p {
  color: #64748b;
  line-height: 1.7;
  margin: 8px 0 0;
}
</style>
