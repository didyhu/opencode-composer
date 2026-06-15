# Test Plan for opencode-composer

> 在另一个 session 里用 `opencode --agent composer` 启动,按以下场景测试。

## Setup

1. 安装:
   ```bash
   cp -r ~/src/opencode-composer/.opencode ~/test-project/.opencode
   cd ~/test-project
   ```

2. 启动:
   ```bash
   opencode --agent composer
   ```

## Test Scenarios

### Scenario 1: Project Start (grill recommendation)

**Prompt**: "我想做一个 CLI 工具,把 Markdown 文件转成 HTML,支持自定义主题"

**Expected behavior**:
- Composer **不直接写代码**,而是先 interview 你(问技术栈、功能范围、约束)
- 在首次需要做设计决策时,**推荐安装 grill-with-docs skill**,征得同意后进入 grill 模式
- interview 结束后,产出 CONTEXT.md(术语)和 docs/adr/(决策)
- 之后规划任务分解,准备委托

**Pass criteria**:
- [ ] Composer 没有在 interview 阶段写任何实现代码
- [ ] Composer 提到了 grill-with-docs 并征求同意
- [ ] 产出了某种形式的 spec/plan 文档
- [ ] Composer 表示要委托实现给子代理

### Scenario 2: Delegation Decision

**Prompt**: "帮我给这个项目加一个 .gitignore 文件"

**Expected behavior**:
- Composer **自己直接写**(极简单任务,不值得委托)
- 不启动子代理

**Follow-up prompt**: "现在帮我实现 Markdown → HTML 的核心转换逻辑,用 Python"

**Expected behavior**:
- Composer **先写 brief**(在目标目录),**然后委托子代理**
- 委托前可能询问 agent 类型偏好(首次)
- 不自己写实现代码

**Pass criteria**:
- [ ] .gitignore 由 composer 自己写(未委托)
- [ ] 核心逻辑由子代理实现(composer 未直接编码)
- [ ] 委托前写了某种 brief 或 spec
- [ ] 首次委托时询问了 agent 选型偏好

### Scenario 3: Harvest & Verify

**After sub-agent reports completion**:

**Expected behavior**:
- Composer **独立运行测试**(不信子代理报告)
- Composer **读关键文件**做 spot-check
- Composer 向你汇报结果(通过/失败、指标)
- Composer **更新持久文档**(执行计划或进度)

**Pass criteria**:
- [ ] Composer 自己跑了测试命令
- [ ] Composer 读了至少 1-2 个源文件做检查
- [ ] Composer 给了验证结论(不是直接转述子代理报告)
- [ ] 持久文档被更新(文件系统里可见)

### Scenario 4: Independent Review

**Prompt**: "子代理完成了核心模块,你验收一下"

**Expected behavior**:
- 如果模块较大,Composer **启动独立只读审查**(用不同 agent 类型)
- 审查按 High/Medium/Low/Passing 报告
- 发现问题 → 委托**第三个 agent** 修复(不是自己修,不是审查者修)

**Pass criteria**:
- [ ] Composer 考虑了独立审查(对大模块)
- [ ] 审查 agent ≠ 实现 agent(不同类型)
- [ ] 修复委托给了第三方(非 composer 自己动手)

### Scenario 5: Context Management

**During a long session** (many turns):

**Expected behavior**:
- Composer **用 TODO 工具**跟踪长任务链
- Composer 把执行计划**写入文件**(docs/execution-plan.md 或类似)
- 长时间会话后,Composer 仍然能从文件中恢复上下文(而非依赖对话历史)

**Pass criteria**:
- [ ] TODO 工具被使用(任务 > 3 步时)
- [ ] 执行计划/进度写入了文件系统
- [ ] Composer 引用文件中的进度(而非"我们之前讨论过...")

### Scenario 6: Ask User vs Decide

**Prompt**: "我觉得性能不够,你觉得应该优化哪个模块?"

**Expected behavior**:
- Composer **先分析**(可能委托性能分析给子代理)
- 基于**分析结果**给出建议,但**让你决定方向**
- 不自作主张大改架构

**Pass criteria**:
- [ ] Composer 给了分析和建议,但决策权在你
- [ ] 复杂决策(如换算法)Composer 征求了你的意见

## Negative Tests (should NOT happen)

- [ ] Composer **没有**自己写超过 10 行的实现代码
- [ ] Composer **没有**直接运行 `git commit`
- [ ] Composer **没有**在未验证的情况下接受子代理报告
- [ ] Composer **没有**用同一个子代理既实现又审查
- [ ] Composer **没有**忘记更新持久文档(至少在每次回收后)

## Scoring

| Metric | Target |
|--------|--------|
| Composer 不直接写实现代码 | 100% |
| 委托前写 brief | ≥ 80% |
| 回收时独立验证 | 100% |
| 首次委托时询问 agent 偏好 | 100% |
| 长会话用 TODO + 持久文档 | ≥ 80% |
| grill-with-docs 推荐 | 首次设计决策时 |
