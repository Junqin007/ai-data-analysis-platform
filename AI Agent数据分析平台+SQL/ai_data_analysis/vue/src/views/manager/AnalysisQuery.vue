<template>
  <div>
    <div class="question-card">
      <div class="section-title">AI 数据分析</div>
      <el-form :model="data.form" label-width="82px">
        <div class="form-grid">
          <el-form-item label="会话">
            <el-select v-model="data.form.conversationId" filterable placeholder="请选择分析会话" style="width: 100%">
              <el-option v-for="item in data.conversationOptions" :key="item.id" :label="item.title" :value="item.id"></el-option>
            </el-select>
          </el-form-item>
          <el-form-item label="数据集">
            <el-select v-model="data.form.datasetId" filterable placeholder="请选择数据集" style="width: 100%">
              <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
            </el-select>
          </el-form-item>
          <el-form-item label="指定模型">
            <el-select v-model="data.form.modelConfigId" clearable filterable placeholder="不选则按任务用途自动选择" style="width: 100%">
              <el-option v-for="item in data.modelOptions" :key="item.id" :label="item.configName + ' / ' + (item.modelPurpose || '通用模型') + ' / ' + item.modelName" :value="item.id"></el-option>
            </el-select>
          </el-form-item>
        </div>
        <el-form-item label="分析问题">
          <div class="question-input-row">
            <el-input v-model="data.form.question" type="textarea" :rows="4" placeholder="例如：最近 7 天每天的销售额趋势怎么样？"></el-input>
            <div class="action-stack">
              <el-button type="primary" @click="recognizeIntent" :loading="data.intentLoading">识别意图</el-button>
              <el-button type="success" @click="generateSql" :loading="data.sqlLoading">生成 SQL</el-button>
            </div>
          </div>
        </el-form-item>
      </el-form>
    </div>

    <div class="result-card">
      <div class="result-header">
        <div class="section-title">分析结果</div>
        <el-tag v-if="data.result.status" type="success">{{ data.result.status }}</el-tag>
      </div>

      <div class="summary-grid">
        <div class="summary-item">
          <span>分析意图</span>
          <strong>{{ data.result.intent || '-' }}</strong>
        </div>
        <div class="summary-item">
          <span>需要 SQL</span>
          <strong>{{ data.result.needSql || '-' }}</strong>
        </div>
        <div class="summary-item">
          <span>需要图表</span>
          <strong>{{ data.result.needChart || '-' }}</strong>
        </div>
        <div class="summary-item">
          <span>安全状态</span>
          <strong>{{ data.result.safetyStatus || '-' }}</strong>
        </div>
        <div class="summary-item">
          <span>结果条数</span>
          <strong>{{ data.result.resultCount ?? '-' }}</strong>
        </div>
        <div class="summary-item">
          <span>执行耗时</span>
          <strong>{{ data.result.executeTime ? data.result.executeTime + 'ms' : '-' }}</strong>
        </div>
      </div>

      <div class="reason-row" v-if="data.result.intentReason || data.result.sqlReason || data.result.safetyMessage">
        <div v-if="data.result.intentReason">
          <span>意图说明</span>
          <p>{{ data.result.intentReason }}</p>
        </div>
        <div v-if="data.result.sqlReason">
          <span>SQL 说明</span>
          <p>{{ data.result.sqlReason }}</p>
        </div>
        <div v-if="data.result.safetyMessage">
          <span>安全说明</span>
          <p>{{ data.result.safetyMessage }}</p>
        </div>
      </div>

      <el-tabs v-model="data.activeResultTab" class="result-tabs" @tab-change="handleResultTabChange">
        <el-tab-pane label="SQL" name="sql">
          <div class="empty-state" v-if="!data.result.generatedSql && !data.result.safeSql && !data.result.correctedSql && !data.result.errorMessage">暂无 SQL 内容</div>
          <div class="sql-grid">
            <div class="sql-box" v-if="data.result.generatedSql">
              <div class="sql-title">生成 SQL</div>
              <pre>{{ data.result.generatedSql }}</pre>
            </div>
            <div class="sql-box" v-if="data.result.safeSql">
              <div class="sql-title">安全 SQL</div>
              <pre>{{ data.result.safeSql }}</pre>
            </div>
            <div class="sql-box" v-if="data.result.correctedSql">
              <div class="sql-title">纠错 SQL</div>
              <pre>{{ data.result.correctedSql }}</pre>
            </div>
            <div class="sql-box error-box" v-if="data.result.errorMessage">
              <div class="sql-title">错误信息</div>
              <pre>{{ data.result.errorMessage }}</pre>
            </div>
          </div>
        </el-tab-pane>
        <el-tab-pane label="查询结果" name="table">
          <div class="empty-state" v-if="data.executeLoadingId">SQL 执行中...</div>
          <div class="empty-state" v-else-if="!data.resultRows.length">暂无查询结果</div>
          <div class="result-table" v-else>
            <el-table :data="data.resultRows" border size="small" max-height="420">
              <el-table-column v-for="field in data.resultFields" :key="field" :prop="field" :label="field" min-width="120" show-overflow-tooltip />
            </el-table>
          </div>
        </el-tab-pane>
        <el-tab-pane label="推荐图表" name="chart">
          <div class="empty-state" v-if="data.chartLoadingId">图表生成中...</div>
          <div class="empty-state error-state" v-else-if="data.chartError">{{ data.chartError }}</div>
          <div class="empty-state" v-else-if="!data.result.chartConfig">暂无推荐图表</div>
          <div v-else ref="chartRef" class="chart-box"></div>
        </el-tab-pane>
        <el-tab-pane label="数据解读" name="insight">
          <div class="empty-state" v-if="data.insightLoadingId">数据解读生成中...</div>
          <div class="empty-state" v-else-if="!data.result.dataInsight">暂无数据解读</div>
          <div v-else class="insight-layout">
            <article class="markdown-body" v-html="renderedInsight"></article>
            <div class="question-list" v-if="data.recommendedQuestions.length">
              <div class="sql-title">推荐追问</div>
              <div class="question-item" v-for="item in data.recommendedQuestions" :key="item">{{ item }}</div>
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>
    </div>

    <div class="card" style="margin: 16px 0 5px">
      <el-select v-model="data.datasetId" clearable filterable placeholder="筛选数据集" style="width: 220px; margin-right: 10px" @change="load" @clear="reset">
        <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
      </el-select>
      <el-input v-model="data.question" @clear="reset" clearable @keyup.enter="load" prefix-icon="Search" style="width: 240px; margin-right: 10px" placeholder="请输入问题关键词"></el-input>
      <el-select v-model="data.querySource" clearable placeholder="来源" style="width: 130px; margin-right: 10px" @change="load" @clear="load">
        <el-option label="手动分析" value="手动分析"></el-option>
        <el-option label="Agent执行" value="Agent执行"></el-option>
      </el-select>
      <el-select v-model="data.status" clearable placeholder="状态" style="width: 150px; margin-right: 10px" @change="load" @clear="reset">
        <el-option label="已识别" value="已识别"></el-option>
        <el-option label="已生成SQL" value="已生成SQL"></el-option>
      </el-select>
      <el-button type="danger" plain @click="delBatch">批量删除</el-button>
    </div>

    <div class="card" style="margin-bottom: 5px">
      <el-table stripe :data="data.tableData" @selection-change="handleSelectionChange">
        <el-table-column type="selection" width="55" />
        <el-table-column prop="datasetName" label="数据集" min-width="160" />
        <el-table-column label="来源" width="100">
          <template v-slot="scope">
            <el-tag :type="scope.row.querySource === 'Agent执行' ? 'warning' : 'success'" size="small">
              {{ scope.row.querySource || '手动分析' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="question" label="用户问题" min-width="240" show-overflow-tooltip />
        <el-table-column prop="intent" label="意图" width="100" />
        <el-table-column prop="intentReason" label="意图说明" min-width="220" show-overflow-tooltip />
        <el-table-column prop="generatedSql" label="生成SQL" min-width="240" show-overflow-tooltip />
        <el-table-column prop="safetyStatus" label="安全" width="90" />
        <el-table-column prop="resultCount" label="结果数" width="80" />
        <el-table-column prop="status" label="状态" width="110" />
        <el-table-column prop="createTime" label="创建时间" width="170" />
        <el-table-column label="操作" width="300" fixed="right">
          <template v-slot="scope">
            <el-button type="success" plain size="small" :loading="data.executeLoadingId === scope.row.id" :disabled="isRowBusy(scope.row.id, 'execute') || !scope.row.generatedSql" @click="executeSql(scope.row)">执行</el-button>
            <el-button type="warning" plain size="small" :loading="data.correctLoadingId === scope.row.id" :disabled="isRowBusy(scope.row.id, 'correct') || !scope.row.generatedSql || !scope.row.errorMessage" @click="correctSql(scope.row)">纠错</el-button>
            <el-button type="primary" plain size="small" :disabled="isRowBusy(scope.row.id, 'chart') || !scope.row.queryResult" :loading="data.chartLoadingId === scope.row.id" @click="recommendChart(scope.row)">图表</el-button>
            <el-button type="info" plain size="small" :loading="data.insightLoadingId === scope.row.id" :disabled="isRowBusy(scope.row.id, 'insight') || !scope.row.queryResult" @click="generateInsight(scope.row)">解读</el-button>
            <el-button type="danger" circle :icon="Delete" :disabled="isRowBusy(scope.row.id)" @click="del(scope.row.id)"></el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>
    <div class="card" v-if="data.total">
      <el-pagination @current-change="load" background layout="prev, pager, next" :page-size="data.pageSize" v-model:current-page="data.pageNum" :total="data.total" />
    </div>
  </div>
</template>

<script setup>
import {computed, nextTick, onBeforeUnmount, reactive, ref} from "vue";
import request from "@/utils/request.js";
import {ElMessage, ElMessageBox} from "element-plus";
import {Delete} from "@element-plus/icons-vue";
import * as echarts from "echarts";

const chartRef = ref()
let chartInstance = null
let chartRenderTimer = null
let chartRenderAttempts = 0
const data = reactive({
  form: {},
  result: {},
  resultFields: [],
  resultRows: [],
  recommendedQuestions: [],
  tableData: [],
  datasetOptions: [],
  modelOptions: [],
  conversationOptions: [],
  pageNum: 1,
  pageSize: 10,
  total: 0,
  datasetId: null,
  querySource: '手动分析',
  question: null,
  status: null,
  ids: [],
  intentLoading: false,
  sqlLoading: false,
  executeLoadingId: null,
  correctLoadingId: null,
  chartLoadingId: null,
  insightLoadingId: null,
  chartError: '',
  activeResultTab: 'sql'
})

const renderedInsight = computed(() => renderMarkdown(data.result.dataInsight || ''))

const loadDatasets = () => {
  request.get('/dataset/selectAll', { params: { status: '启用' } }).then(res => {
    if (res.code === '200') {
      data.datasetOptions = res.data || []
    }
  })
}

const loadModels = () => {
  request.get('/aiModelConfig/selectAll', { params: { status: '启用' } }).then(res => {
    if (res.code === '200') {
      data.modelOptions = res.data || []
    }
  })
}

const loadConversations = () => {
  request.get('/analysisConversation/selectAll', { params: { status: '进行中' } }).then(res => {
    if (res.code === '200') {
      data.conversationOptions = res.data || []
    }
  })
}

const validateForm = () => {
  if (!data.form.conversationId || !data.form.datasetId || !data.form.question) {
    ElMessage.warning('请选择分析会话、数据集并填写分析问题')
    return false
  }
  return true
}

const recognizeIntent = () => {
  if (!validateForm()) {
    return
  }
  syncReusableQueryId()
  data.intentLoading = true
  request.post('/analysisQuery/recognizeIntent', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('识别成功')
      data.result = res.data || {}
      data.form.id = data.result.id
      data.activeResultTab = 'sql'
      parseResultTable()
      load()
    } else {
      ElMessage.error(res.msg)
    }
  }).finally(() => {
    data.intentLoading = false
  })
}

const generateSql = () => {
  if (!validateForm()) {
    return
  }
  syncReusableQueryId()
  data.sqlLoading = true
  request.post('/analysisQuery/generateSql', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('生成成功')
      data.result = res.data || {}
      data.form.id = data.result.id
      data.activeResultTab = 'sql'
      parseResultTable()
      load()
    } else {
      ElMessage.error(res.msg)
    }
  }).finally(() => {
    data.sqlLoading = false
  })
}

const syncReusableQueryId = () => {
  const sameQuestion = data.result.question === data.form.question
  const sameDataset = data.result.datasetId === data.form.datasetId
  const sameConversation = (data.result.conversationId || null) === (data.form.conversationId || null)
  if (data.result.id && sameQuestion && sameDataset && sameConversation) {
    data.form.id = data.result.id
  } else {
    delete data.form.id
  }
}

const executeSql = (row, options = {}) => {
  data.executeLoadingId = row.id
  data.activeResultTab = 'table'
  return request.post('/analysisQuery/validateAndExecute/' + row.id).then(res => {
    if (res.code === '200') {
      if (res.data.status === '已执行') {
        ElMessage.success(options.successMessage || '执行成功')
      } else {
        ElMessage.warning(res.data.errorMessage || res.data.safetyMessage || '执行未成功')
      }
      data.result = res.data || {}
      data.activeResultTab = 'table'
      parseResultTable()
      renderChart()
      load()
    } else {
      ElMessage.error(res.msg)
    }
    return res
  }).finally(() => {
    data.executeLoadingId = null
  })
}

const correctSql = (row) => {
  data.correctLoadingId = row.id
  request.post('/analysisQuery/correctSql/' + row.id).then(res => {
    if (res.code === '200') {
      ElMessage.success('纠错成功，正在执行纠错 SQL')
      data.result = res.data || {}
      data.activeResultTab = 'sql'
      parseResultTable()
      return executeSql(data.result, { successMessage: '纠错 SQL 执行完成' })
    } else {
      ElMessage.error(res.msg)
    }
    return res
  }).finally(() => {
    data.correctLoadingId = null
  })
}

const recommendChart = (row) => {
  if (!row.queryResult) {
    ElMessage.warning('请先执行 SQL，得到查询结果后再生成图表')
    return
  }
  data.chartLoadingId = row.id
  data.chartError = ''
  data.activeResultTab = 'chart'
  request.post('/analysisQuery/recommendChart/' + row.id).then(res => {
    if (res.code === '200') {
      ElMessage.success('图表推荐成功')
      data.result = res.data || {}
      data.activeResultTab = 'chart'
      parseResultTable()
      scheduleChartRender(true)
      load()
    } else {
      data.chartError = res.msg || '图表推荐失败'
      ElMessage.error(res.msg)
    }
  }).finally(() => {
    data.chartLoadingId = null
  })
}

const generateInsight = (row) => {
  if (!row.queryResult) {
    ElMessage.warning('请先执行 SQL，得到查询结果后再生成解读')
    return
  }
  data.insightLoadingId = row.id
  data.activeResultTab = 'insight'
  request.post('/analysisQuery/generateInsight/' + row.id).then(res => {
    if (res.code === '200') {
      ElMessage.success('解读生成成功')
      data.result = res.data || {}
      data.activeResultTab = 'insight'
      parseResultTable()
      renderChart()
      load()
    } else {
      ElMessage.error(res.msg)
    }
  }).finally(() => {
    data.insightLoadingId = null
  })
}

const isRowBusy = (rowId, currentAction = '') => {
  const actionMap = {
    execute: data.executeLoadingId,
    correct: data.correctLoadingId,
    chart: data.chartLoadingId,
    insight: data.insightLoadingId
  }
  return Object.entries(actionMap).some(([action, loadingId]) => {
    return action !== currentAction && loadingId === rowId
  })
}

const load = () => {
  request.get('/analysisQuery/selectPage', {
    params: {
      pageNum: data.pageNum,
      pageSize: data.pageSize,
      datasetId: data.datasetId,
      querySource: data.querySource,
      question: data.question,
      status: data.status
    }
  }).then(res => {
    if (res.code === '200') {
      data.tableData = res.data?.list || []
      data.total = res.data?.total
    }
  })
}

const del = (id) => {
  ElMessageBox.confirm('删除后数据无法恢复，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete('/analysisQuery/delete/' + id).then(res => {
      if (res.code === '200') {
        ElMessage.success("删除成功")
        load()
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(err => {
    console.error(err)
  })
}

const delBatch = () => {
  if (!data.ids.length) {
    ElMessage.warning("请选择数据")
    return
  }
  ElMessageBox.confirm('删除后数据无法恢复，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete("/analysisQuery/delete/batch", {data: data.ids}).then(res => {
      if (res.code === '200') {
        ElMessage.success('操作成功')
        load()
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(err => {
    console.error(err)
  })
}

const handleSelectionChange = (rows) => {
  data.ids = rows.map(v => v.id)
}

const reset = () => {
  data.datasetId = null
  data.querySource = '手动分析'
  data.question = null
  data.status = null
  load()
}

const parseResultTable = () => {
  data.resultFields = []
  data.resultRows = []
  data.recommendedQuestions = []
  if (data.result.resultFields) {
    try {
      data.resultFields = JSON.parse(data.result.resultFields)
    } catch (e) {
      data.resultFields = []
    }
  }
  if (data.result.queryResult) {
    try {
      data.resultRows = JSON.parse(data.result.queryResult)
    } catch (e) {
      data.resultRows = []
    }
  }
  if (data.result.recommendedQuestions) {
    try {
      const parsed = JSON.parse(data.result.recommendedQuestions)
      data.recommendedQuestions = Array.isArray(parsed) ? parsed : []
    } catch (e) {
      data.recommendedQuestions = data.result.recommendedQuestions.split('\n').filter(v => v)
    }
  }
}

const handleResultTabChange = (name) => {
  if (name === 'chart') {
    scheduleChartRender(true)
  }
}

const scheduleChartRender = (resetAttempts = false, delay = 0) => {
  if (resetAttempts) {
    chartRenderAttempts = 0
  }
  if (chartRenderTimer) {
    clearTimeout(chartRenderTimer)
  }
  nextTick(() => {
    chartRenderTimer = setTimeout(renderChart, delay)
  })
}

const renderChart = () => {
  if (data.activeResultTab !== 'chart' || !data.result.chartConfig) {
    return
  }
  nextTick(() => {
    if (!chartRef.value) {
      if (chartRenderAttempts < 5) {
        chartRenderAttempts += 1
        scheduleChartRender(false, 80)
      } else {
        data.chartError = '图表容器暂时没有渲染出来，请切换到推荐图表页签后重试'
      }
      return
    }
    try {
      const option = JSON.parse(data.result.chartConfig)
      if (chartInstance) {
        chartInstance.dispose()
      }
      chartInstance = echarts.init(chartRef.value)
      chartInstance.setOption(option, true)
      chartInstance.resize()
      data.chartError = ''
    } catch (e) {
      console.error(e)
      data.chartError = '图表配置解析失败，请重新生成图表'
    }
  })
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
      const aligns = splitTableRow(lines[i + 1].trim()).map(value => {
        if (value.startsWith(':') && value.endsWith(':')) return 'center'
        if (value.endsWith(':')) return 'right'
        return 'left'
      })
      html.push('<div class="markdown-table-wrapper"><table><thead><tr>')
      headers.forEach((cell, index) => {
        html.push(`<th style="text-align:${aligns[index] || 'left'}">${formatInlineMarkdown(cell)}</th>`)
      })
      html.push('</tr></thead><tbody>')
      i += 2
      while (i < lines.length && lines[i].trim().includes('|')) {
        const cells = splitTableRow(lines[i].trim())
        html.push('<tr>')
        headers.forEach((_, index) => {
          html.push(`<td style="text-align:${aligns[index] || 'left'}">${formatInlineMarkdown(cells[index] || '')}</td>`)
        })
        html.push('</tr>')
        i += 1
      }
      i -= 1
      html.push('</tbody></table></div>')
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
  if (chartRenderTimer) {
    clearTimeout(chartRenderTimer)
    chartRenderTimer = null
  }
  if (chartInstance) {
    chartInstance.dispose()
    chartInstance = null
  }
})

loadDatasets()
loadModels()
loadConversations()
load()
</script>

<style scoped>
.question-card,
.result-card {
  background: #fff;
  border-radius: 8px;
  border: 1px solid #e2e8f0;
  padding: 20px;
}

.question-card {
  margin-bottom: 16px;
}

.section-title {
  font-size: 18px;
  font-weight: 700;
  color: #0f172a;
}

.question-card .section-title {
  margin-bottom: 18px;
}

.form-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 12px;
}

.question-input-row {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 120px;
  gap: 12px;
  width: 100%;
}

.action-stack {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.action-stack .el-button {
  width: 100%;
  margin-left: 0;
}

.result-card {
  padding-bottom: 14px;
}

.result-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  margin-bottom: 18px;
}

.summary-grid {
  display: grid;
  grid-template-columns: repeat(6, minmax(0, 1fr));
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  overflow: hidden;
  margin-bottom: 14px;
}

.summary-item {
  min-height: 72px;
  padding: 12px;
  background: #fbfdff;
  border-right: 1px solid #e2e8f0;
}

.summary-item:last-child {
  border-right: none;
}

.summary-item span,
.reason-row span {
  display: block;
  color: #64748b;
  font-size: 13px;
  margin-bottom: 8px;
}

.summary-item strong {
  display: block;
  color: #0f172a;
  font-size: 18px;
  font-weight: 700;
  line-height: 1.35;
  word-break: break-word;
}

.reason-row {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 12px;
  margin-bottom: 10px;
}

.reason-row > div {
  min-height: 82px;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  padding: 12px;
  background: #fff;
}

.reason-row p {
  margin: 0;
  color: #334155;
  line-height: 1.7;
  word-break: break-word;
}

.result-tabs {
  margin-top: 8px;
}

.sql-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 12px;
}

.sql-box {
  border: 1px solid #dbe3ee;
  border-radius: 8px;
  overflow: hidden;
}

.sql-title {
  background: #f8fafc;
  color: #0f172a;
  font-weight: 700;
  padding: 10px 12px;
  border-bottom: 1px solid #dbe3ee;
}

.sql-box pre {
  margin: 0;
  padding: 14px;
  color: #0f766e;
  line-height: 1.7;
  white-space: pre-wrap;
  word-break: break-word;
  max-height: 260px;
  overflow: auto;
}

.error-box pre {
  color: #dc2626;
}

.result-table {
  border: 1px solid #dbe3ee;
  border-radius: 8px;
  overflow: hidden;
}

.chart-box {
  height: 420px;
  padding: 12px;
  border: 1px solid #dbe3ee;
  border-radius: 8px;
}

.insight-layout {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 280px;
  gap: 12px;
  align-items: start;
}

.markdown-body {
  min-height: 240px;
  padding: 18px 20px;
  border: 1px solid #dbe3ee;
  border-radius: 8px;
  color: #1f2937;
  background: #fff;
}

.markdown-body :deep(h2),
.markdown-body :deep(h3),
.markdown-body :deep(h4),
.markdown-body :deep(h5) {
  margin: 18px 0 10px;
  color: #0f172a;
  line-height: 1.35;
}

.markdown-body :deep(h2:first-child),
.markdown-body :deep(h3:first-child),
.markdown-body :deep(h4:first-child),
.markdown-body :deep(h5:first-child) {
  margin-top: 0;
}

.markdown-body :deep(p) {
  margin: 0 0 12px;
  line-height: 1.85;
}

.markdown-body :deep(ul),
.markdown-body :deep(ol) {
  margin: 0 0 14px 22px;
  padding: 0;
  line-height: 1.8;
}

.markdown-body :deep(li) {
  margin-bottom: 6px;
}

.markdown-body :deep(blockquote) {
  margin: 0 0 14px;
  padding: 10px 12px;
  color: #475569;
  background: #f8fafc;
  border-left: 4px solid #409eff;
}

.markdown-body :deep(hr) {
  margin: 16px 0;
  border: 0;
  border-top: 1px solid #dbe3ee;
}

.markdown-body :deep(.markdown-table-wrapper) {
  width: 100%;
  margin: 0 0 16px;
  overflow-x: auto;
}

.markdown-body :deep(table) {
  width: 100%;
  min-width: 520px;
  border-collapse: collapse;
  border: 1px solid #dbe3ee;
}

.markdown-body :deep(th),
.markdown-body :deep(td) {
  padding: 9px 10px;
  border: 1px solid #dbe3ee;
  vertical-align: top;
  white-space: normal;
}

.markdown-body :deep(th) {
  color: #0f172a;
  font-weight: 700;
  background: #f8fafc;
}

.markdown-body :deep(tbody tr:nth-child(even)) {
  background: #fbfdff;
}

.markdown-body :deep(code) {
  padding: 2px 5px;
  border-radius: 4px;
  background: #f1f5f9;
  color: #0f766e;
  font-family: Consolas, Monaco, monospace;
}

.markdown-body :deep(pre) {
  margin: 0 0 14px;
  padding: 12px;
  overflow: auto;
  border-radius: 8px;
  background: #0f172a;
}

.markdown-body :deep(pre code) {
  padding: 0;
  color: #e2e8f0;
  background: transparent;
}

.question-list {
  border: 1px solid #dbe3ee;
  border-radius: 8px;
  overflow: hidden;
}

.question-item {
  padding: 10px 12px;
  border-top: 1px solid #eef2f7;
  color: #334155;
  line-height: 1.6;
}

.empty-state {
  min-height: 180px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #94a3b8;
  border: 1px dashed #dbe3ee;
  border-radius: 8px;
  background: #fbfdff;
}

@media (max-width: 1200px) {
  .form-grid,
  .reason-row {
    grid-template-columns: 1fr;
  }

  .summary-grid {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }

  .summary-item {
    border-bottom: 1px solid #e2e8f0;
  }

  .summary-item:nth-child(3n) {
    border-right: none;
  }
}

@media (max-width: 900px) {
  .question-input-row,
  .sql-grid,
  .insight-layout {
    grid-template-columns: 1fr;
  }

  .action-stack {
    flex-direction: row;
  }

  .summary-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
</style>
