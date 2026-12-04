<template>
  <div>
    <div class="report-layout">
      <div class="report-form">
        <div class="section-title">生成分析报告</div>
        <el-form :model="data.form" label-width="118px">
          <el-form-item label="分析计划">
            <el-select v-model="data.form.planId" filterable placeholder="请选择分析计划" style="width: 100%">
              <el-option v-for="item in data.planOptions" :key="item.id" :label="item.planTitle || item.goal" :value="item.id"></el-option>
            </el-select>
          </el-form-item>
          <el-form-item label="报告生成模型">
            <el-select v-model="data.form.modelConfigId" clearable filterable placeholder="不选则优先使用报告生成模型" style="width: 100%">
              <el-option v-for="item in data.modelOptions" :key="item.id" :label="item.configName + ' / ' + (item.modelPurpose || '通用模型') + ' / ' + item.modelName" :value="item.id"></el-option>
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="generate" :loading="data.loading">生成报告</el-button>
          </el-form-item>
        </el-form>
        <div class="report-preview" v-if="data.result.reportContent">
          <h3>{{ data.result.reportTitle }}</h3>
          <article class="markdown-body" v-html="renderedReport"></article>
          <div class="report-charts" v-if="data.chartItems.length">
            <div class="chart-card" v-for="item in data.chartItems" :key="item.stepId">
              <div class="chart-title">{{ item.stepIndex }}. {{ item.chartTitle || item.stepName }}</div>
              <div class="chart-subtitle">{{ item.analysisQuestion }}</div>
              <div :id="'report-chart-' + item.stepId" class="report-chart-box"></div>
            </div>
          </div>
        </div>
      </div>
      <div class="report-history">
        <div class="section-title">报告历史</div>
        <el-table stripe :data="data.tableData" class="report-history-table">
          <el-table-column prop="reportTitle" label="报告标题" min-width="160" />
          <el-table-column prop="datasetName" label="数据集" min-width="140" />
          <el-table-column prop="reportStatus" label="状态" width="90" />
          <el-table-column prop="createTime" label="创建时间" width="170" />
          <el-table-column label="操作" width="128" fixed="right" align="center">
            <template v-slot="scope">
              <div class="table-actions">
                <el-button type="primary" link @click="showReport(scope.row)">查看</el-button>
                <el-button type="danger" link @click="del(scope.row)">删除</el-button>
              </div>
            </template>
          </el-table-column>
        </el-table>
      </div>
    </div>
  </div>
</template>

<script setup>
import {computed, nextTick, onBeforeUnmount, reactive} from "vue";
import request from "@/utils/request.js";
import {ElMessage, ElMessageBox} from "element-plus";
import * as echarts from "echarts";

let chartInstances = []
const data = reactive({ form: {}, result: {}, chartItems: [], tableData: [], planOptions: [], modelOptions: [], loading: false })
const renderedReport = computed(() => renderMarkdown(data.result.reportContent || ''))
const loadOptions = () => {
  request.get('/agentPlan/selectAll', { params: { status: '已生成' } }).then(res => { if (res.code === '200') data.planOptions = res.data || [] })
  request.get('/aiModelConfig/selectAll', { params: { status: '启用' } }).then(res => { if (res.code === '200') data.modelOptions = res.data || [] })
}
const load = () => request.get('/analysisReport/selectPage', { params: { pageNum: 1, pageSize: 10 } }).then(res => { if (res.code === '200') data.tableData = res.data?.list || [] })
const generate = () => {
  if (!data.form.planId) { ElMessage.warning('请选择分析计划'); return }
  data.loading = true
  request.post('/analysisReport/generate', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('生成成功')
      showReport(res.data || {})
      load()
    } else { ElMessage.error(res.msg) }
  }).finally(() => data.loading = false)
}

const showReport = (report) => {
  if (!report?.id) {
    data.result = report || {}
    data.chartItems = []
    disposeReportCharts()
    return
  }
  request.get('/analysisReport/detail/' + report.id).then(res => {
    if (res.code === '200') {
      data.result = res.data?.report || report
      data.chartItems = normalizeChartItems(res.data?.charts || [])
      renderReportCharts()
    } else {
      ElMessage.error(res.msg)
    }
  })
}

const del = (report) => {
  ElMessageBox.confirm('删除后无法恢复，确定删除该报告吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete('/analysisReport/delete/' + report.id).then(res => {
      if (res.code === '200') {
        ElMessage.success('删除成功')
        if (data.result.id === report.id) {
          data.result = {}
          data.chartItems = []
          disposeReportCharts()
        }
        load()
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(() => {})
}

const renderReportCharts = () => {
  nextTick(() => {
    disposeReportCharts()
    data.chartItems.forEach(item => {
      const el = document.getElementById('report-chart-' + item.stepId)
      if (!el || !item.chartConfig) {
        return
      }
      try {
        const chart = echarts.init(el)
        chart.setOption(item.chartOption, true)
        chart.resize()
        chartInstances.push(chart)
      } catch (e) {
        console.error(e)
      }
    })
  })
}

const normalizeChartItems = (items) => {
  return items.map(item => {
    try {
      const chartOption = JSON.parse(item.chartConfig || '{}')
      return hasChartData(chartOption) ? { ...item, chartOption } : null
    } catch (e) {
      return null
    }
  }).filter(Boolean)
}

const hasChartData = (option) => {
  const series = Array.isArray(option?.series) ? option.series : []
  return series.some(item => Array.isArray(item?.data) && item.data.some(hasValue))
}

const hasValue = (value) => {
  if (value === null || value === undefined || value === '') {
    return false
  }
  if (Array.isArray(value)) {
    return value.some(hasValue)
  }
  if (typeof value === 'object') {
    return hasValue(value.value)
  }
  return true
}

const disposeReportCharts = () => {
  chartInstances.forEach(chart => chart.dispose())
  chartInstances = []
}

const renderMarkdown = (text) => {
  if (!text) {
    return ''
  }
  const lines = escapeHtml(text).split(/\r?\n/)
  const html = []
  let inCode = false
  let listType = null
  const closeList = () => {
    if (listType) {
      html.push(`</${listType}>`)
      listType = null
    }
  }
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i]
    const trimmed = line.trim()
    if (trimmed.startsWith('```')) {
      if (inCode) {
        html.push('</code></pre>')
        inCode = false
      } else {
        closeList()
        html.push('<pre><code>')
        inCode = true
      }
      continue
    }
    if (inCode) {
      html.push(line + '\n')
      continue
    }
    if (!trimmed) {
      closeList()
      continue
    }
    if (/^(-{3,}|\*{3,}|_{3,})$/.test(trimmed)) {
      closeList()
      html.push('<hr>')
      continue
    }
    const heading = trimmed.match(/^(#{1,4})\s+(.+)$/)
    if (heading) {
      closeList()
      const level = Math.min(heading[1].length + 1, 5)
      html.push(`<h${level}>${formatInlineMarkdown(heading[2])}</h${level}>`)
      continue
    }
    const ordered = trimmed.match(/^\d+\.\s+(.+)$/)
    if (ordered) {
      if (listType !== 'ol') {
        closeList()
        listType = 'ol'
        html.push('<ol>')
      }
      html.push(`<li>${formatInlineMarkdown(ordered[1])}</li>`)
      continue
    }
    const unordered = trimmed.match(/^[-*]\s+(.+)$/)
    if (unordered) {
      if (listType !== 'ul') {
        closeList()
        listType = 'ul'
        html.push('<ul>')
      }
      html.push(`<li>${formatInlineMarkdown(unordered[1])}</li>`)
      continue
    }
    if (trimmed.startsWith('&gt;')) {
      closeList()
      html.push(`<blockquote>${formatInlineMarkdown(trimmed.replace(/^&gt;\s?/, ''))}</blockquote>`)
      continue
    }
    if (isTableHeader(trimmed, lines[i + 1]?.trim())) {
      closeList()
      const headers = splitTableRow(trimmed)
      const aligns = splitTableRow(lines[i + 1].trim()).map(v => {
        if (v.startsWith(':') && v.endsWith(':')) return 'center'
        if (v.endsWith(':')) return 'right'
        return 'left'
      })
      html.push('<table><thead><tr>')
      headers.forEach((cell, index) => html.push(`<th style="text-align:${aligns[index] || 'left'}">${formatInlineMarkdown(cell)}</th>`))
      html.push('</tr></thead><tbody>')
      i += 2
      while (i < lines.length && lines[i].trim().includes('|')) {
        const cells = splitTableRow(lines[i].trim())
        html.push('<tr>')
        headers.forEach((_, index) => html.push(`<td style="text-align:${aligns[index] || 'left'}">${formatInlineMarkdown(cells[index] || '')}</td>`))
        html.push('</tr>')
        i += 1
      }
      i -= 1
      html.push('</tbody></table>')
      continue
    }
    closeList()
    html.push(`<p>${formatInlineMarkdown(trimmed)}</p>`)
  }
  closeList()
  if (inCode) {
    html.push('</code></pre>')
  }
  return html.join('')
}

const isTableHeader = (line, nextLine) => {
  return line?.includes('|') && /^(\|?\s*:?-{3,}:?\s*)+(\|\s*:?-{3,}:?\s*)+\|?$/.test(nextLine || '')
}

const splitTableRow = (line) => {
  return line.replace(/^\|/, '').replace(/\|$/, '').split('|').map(cell => cell.trim())
}

const escapeHtml = (text) => {
  return String(text)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;')
}

const formatInlineMarkdown = (text) => {
  return text
      .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
      .replace(/`([^`]+)`/g, '<code>$1</code>')
}
onBeforeUnmount(() => {
  disposeReportCharts()
})
loadOptions(); load()
</script>

<style scoped>
.report-layout { display: grid; grid-template-columns: minmax(0, 1fr) minmax(420px, .9fr); gap: 16px; }
.report-form, .report-history { background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 20px; }
.section-title { font-size: 18px; font-weight: 700; margin-bottom: 18px; }
.report-history-table { width: 100%; }
.table-actions { display: flex; align-items: center; justify-content: center; gap: 8px; white-space: nowrap; }
.table-actions :deep(.el-button + .el-button) { margin-left: 0; }
.report-preview { border-top: 1px solid #e2e8f0; margin-top: 14px; padding-top: 14px; }
.markdown-body { color: #1f2937; line-height: 1.85; }
.markdown-body :deep(h2),
.markdown-body :deep(h3),
.markdown-body :deep(h4),
.markdown-body :deep(h5) { margin: 18px 0 10px; color: #0f172a; line-height: 1.35; }
.markdown-body :deep(p) { margin: 0 0 12px; }
.markdown-body :deep(ul),
.markdown-body :deep(ol) { margin: 0 0 14px 22px; padding: 0; }
.markdown-body :deep(li) { margin-bottom: 6px; }
.markdown-body :deep(blockquote) { margin: 0 0 14px; padding: 10px 12px; color: #475569; background: #f8fafc; border-left: 4px solid #409eff; }
.markdown-body :deep(hr) { margin: 16px 0; border: 0; border-top: 1px solid #dbe3ee; }
.markdown-body :deep(table) { width: 100%; margin: 0 0 16px; border-collapse: collapse; border: 1px solid #dbe3ee; }
.markdown-body :deep(th),
.markdown-body :deep(td) { padding: 9px 10px; border: 1px solid #dbe3ee; vertical-align: top; }
.markdown-body :deep(th) { background: #f8fafc; color: #0f172a; font-weight: 700; }
.markdown-body :deep(code) { padding: 2px 5px; border-radius: 4px; background: #f1f5f9; color: #0f766e; font-family: Consolas, Monaco, monospace; }
.markdown-body :deep(pre) { margin: 0 0 14px; padding: 12px; overflow: auto; border-radius: 8px; background: #0f172a; }
.markdown-body :deep(pre code) { padding: 0; color: #e2e8f0; background: transparent; }
.report-charts { margin-top: 18px; display: grid; gap: 14px; }
.chart-card { border: 1px solid #dbe3ee; border-radius: 8px; padding: 14px; background: #fff; }
.chart-title { color: #0f172a; font-size: 15px; font-weight: 700; margin-bottom: 6px; }
.chart-subtitle { color: #64748b; line-height: 1.6; margin-bottom: 10px; }
.report-chart-box { height: 360px; }
</style>
