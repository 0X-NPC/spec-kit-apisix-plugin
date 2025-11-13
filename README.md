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