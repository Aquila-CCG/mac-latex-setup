# 统计学课程报告模板

在 VS Code 中打开整个 Academic-Workspace 文件夹。打开 examples/zh/main.tex 并编辑 修改标题与作者，在 sections/ 中分别撰写研究问题、统计方法、结果和讨论。宏包集中在 preamble.tex，文献条目写在 references.bib，插图放在 figures/。

保存 LaTeX 源文件后，LaTeX Workshop 使用 MacTeX 的 latexmk、XeLaTeX 和 Biber 构建报告。首次可从命令面板运行 **LaTeX Workshop: View LaTeX PDF file** 打开右侧预览，之后预览随构建刷新。也可在 examples/zh 目录运行：

~~~sh
env PATH="/Library/TeX/texbin:$PATH" /Library/TeX/texbin/latexmk -xelatex -synctex=1 -interaction=nonstopmode -halt-on-error -file-line-error -outdir=build main.tex
~~~

成品为 build/main.pdf。示例分数仅用于演示，请替换为课程数据与相应分析。示例矢量图源码在 figures/group-means.tex，修改后可从 examples/zh 目录运行：

~~~sh
/Library/TeX/texbin/pdflatex -halt-on-error -output-directory=figures figures/group-means.tex
~~~
