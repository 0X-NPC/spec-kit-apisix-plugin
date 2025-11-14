# 一、环境要求
本地机器需要先安装2个工具：
1. [Specify CLI](https://github.com/github/spec-kit)
2. [Qwen Code](https://github.com/QwenLM/qwen-code)
> 说明：工具依赖Python，注意先准备好 Python、Node.js 20+ 环境。

# 二、使用方法
**项目初始化**
```shell
# 运行初始化，指定Qwen工具，使用 --force 可覆盖现有模板（如果需要）
# 在项目根目录执行下面的命令初始化
specify init . --force --ai qwen
```
> 说明：运行初始化命令后，会生成 `.specify` `.qwen`文件夹，里面包含了工作流模板化的说明。


**环境检查**

运行下面的命令可以检查当前环境，如果工具正常，列表中会先显示 available.
```shell
specify check
```

**开始使用**

初始化完成之后，就可以开始使用自己选择的对应的工具进行开发了，比如输入`qwen`命令，根据提示登录或配置Key之后，即可开始进入SDD（Spec-Driven Development）开发。
> 如果选择的是 gemini-cli，则输入`gemini`进入开发

## 开发流程
```text
+-------------------+    +-------------------+    +-------------------+
|   1. Specify      | -> |   2. Clarify      | -> |   3. Plan         |
|   定义行为规范      |    |   明确参数/细节     |    |  设计实现方案       |
+-------------------+    +-------------------+    +-------------------+
                                                         |
                                                         v
                                                  +-------------------+
                                                  |   4. Tasks        |
                                                  |   拆分开发任务      |
                                                  +-------------------+
                                                         |
                                                         v
                                                  +-------------------+
                                                  |   5. Implement    |
                                                  |   编码插件逻辑      |
                                                  +-------------------+
                                                         |
                                                         v
                                                  +-------------------+
                                                  |   6. Test / Check |
                                                  |   是否满足Spec     |
                                                  +-------------------+
                                                         |
                                           +-------------+----------------+
                                           |                              |
                                          No                             Yes
                                           |                              |
                                           v                              v
                                +--------------------------+      +-----------------+
                                | 修正 Spec / Plan / Tasks  |      |     完成        |
                                |     调整设计或任务          |      +-----------------+
                                +-----------+--------------+
                                            |
                                            v
                                      回到 4. Tasks

```

**/speckit.specify**

通过该命令描述自己的需求。
```shell
/speckit.specify 增强code-tagger-logger插件特性，目前code-tagger-logger插件的实现在plugins/code-tagger-logger.lua，已有特性在插件文件头部；这次期望增加对响应体J
  SON对象中子对象属性的匹配，比如data.bizCode表示响应体data对象下的bizCode属性，data是响应体主对象的属性;非JSON格式响应体子对象属性不支持匹配，设计一个特性的属性
  值表达为未知状态即可（原主对象属性匹配在非完整JSON下会降级为正则匹配，子对象属性匹配不做降级匹配）
```
1. 会自动创建一个新的 git 分支
2. 生成 spec.md 、checklists 文件

如果需要对这一步生成的内容进一步完善，可以直接通过对话（Chat）方式进一步交互。
如：运行完上一步命令之后，直接在交互框中输入：
> 不要标记为"unknown"字符串值，期望标记一个数值型的值来表达未值状态，例如：9，这个值期望也能支持自定义配置，默认为9即可。

**/speckit.clarify**

通过该命令可以引导进一步明确需求和实现上的要求，会产生QA交互，可以根据自己的具体情况进行回复。

QA交互内容最终记录在 `spec.md` 文件 **Clarifications** 章节。

**/speckit.plan**

创建技术实现计划，结合指定的技术栈和架构选择，生成一个详细的技术方案。

生成的内容有：
- plan.md : 技术实现方案
- research.md : 技术调研内容
- data-model.md : 数据模型
- quickstart.md

`contracts`、`checklists`目录下也会生成一些文件。

**/speckit.tasks**

生成代码实现任务计划表。

**/speckit.analyze**

在生成代码前，可以运行该命令检查项目中不同规范文档之间是否存在矛盾或遗漏，确保它们相互匹配且完整。

> 在`/speckit.tasks`命令之后, 在`/speckit.implement`命令之前运行。

**/speckit.implement**

根据计划执行所有任务，以构建功能。
