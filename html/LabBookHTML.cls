% ==============================================================================
%  LabBookHTML.cls -- HTML (lwarp) variant of LabBook.cls (LabOpt).
%  The print class is NOT touched, the chapters stay identical. Only what HTML needs:
%  lwarp first, then the picture styles (cut out of LabBook.cls), the math macros
%  and HTML-friendly versions of \makeworktitle / \keywords / \abstract.
%  Pipeline: html/build-html.ps1 (see there); the shared parts are cut out by html/tools/prepare_html.py.
% ==============================================================================
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{LabBookHTML}[2026/11/23 lwarp variant of LabBook (LabOpt)]
\LoadClass[onecolumn,twoside]{book}
\RequirePackage{iftex}
\RequirePackage{etoolbox}
% Parts of the print class (prepare_html.py cuts them out of LabBook.cls into _html/shared-*.tex)
\newcommand{\LabShared}[1]{\InputIfFileExists{_html/shared-#1.tex}{}{\ClassError{LabBookHTML}{_html/shared-#1.tex is missing}{Run python prepare_html.py first.}}}
% ---- lwarp must be loaded before other packages --------------------------------
\RequirePackage[HTMLFilename={ch},mathjax]{lwarp}
\boolfalse{FileSectionNames}
\setcounter{FileDepth}{0}        % one HTML page per part (theory) and per chapter (lab work)
\setcounter{tocdepth}{1}
\setcounter{secnumdepth}{2}
\renewcommand{\thesection}{\arabic{section}}    % as in LabBook.cls: sections are numbered inside a work / a theory part
\HTMLLanguage{uk}
\CSSFilename{conspect.css}       % styles live in html/assets/conspect.css (published to online/assets/)

% ---- language and fonts (fonts matter only for pictures made by lateximage) ----
\RequirePackage{fontspec}
\IfFontExistsTF{stix}{\setmainfont{stix}}{\IfFontExistsTF{STIX Two Text}{\setmainfont{STIX Two Text}}{\setmainfont{FreeSerif}}}
\IfFontExistsTF{CMU Sans Serif}{\setsansfont{CMU Sans Serif}}{\setsansfont{FreeSans}}
% lwarp types HTML tags in the monospace font; ligatures of some fonts break "-->" and "</": switch them off
\IfFontExistsTF{CMU Typewriter Text}{\setmonofont{CMU Typewriter Text}[RawFeature={-calt,-liga}]}{\setmonofont{FreeMono}}
\defaultfontfeatures{Ligatures={TeX}}
\RequirePackage[english,russian,ukrainian]{babel}
% headings: "Робота 3 Кільця Ньютона", "Теоретична частина" before the part title
\addto\captionsukrainian{\renewcommand{\chaptername}{Робота}\renewcommand{\partname}{Теоретична частина}}
\RequirePackage[unicode]{hyperref}   % lwarp patches it
\RequirePackage[dvipsnames,svgnames,table]{xcolor}
\definecolor{themecolordark}{RGB}{34,102,101}
\definecolor{themecolorlight}{RGB}{153,168,167}

%===============================================================================
%  Math: the same definitions as the print class (used by LaTeX / lateximage);
%  MathJax gets its own copy through lwarp-mathjax.tex (see \input at the end).
%===============================================================================
\RequirePackage[math-style=TeX,bold-style=TeX]{unicode-math}
\IfFontExistsTF{Stix Two Math}{\setmathfont{Stix Two Math}}{\setmathfont{Latin Modern Math}}
\RequirePackage{amsmath}
\RequirePackage{esint}
\RequirePackage{nicefrac}\let\nfrac\nicefrac
% math macros (\vect, \Efield, ...): html/mathmacros.tex -> _html/shared-mathmacros.tex (the same source for MathJax)
\LabShared{mathmacros}
\def\eff{e\kern-.3ex f\kern-.5ex f}
\RequirePackage{booktabs,multirow,array,tabularx,colortbl,makecell}
\RequirePackage[justification=centering,labelsep=period]{caption}
\RequirePackage{subcaption}
\RequirePackage{wrapfig}            % lwarp makes wrapfigure / wraptable ordinary floats
\RequirePackage[inline]{enumitem}\setlist{nosep}
\RequirePackage{currfile}
\def\tabcaption{\def\@captype{table}\caption}
\def\figcaption{\def\@captype{figure}\caption}
\providecommand{\Needspace}[1]{}    % print only
\providecommand{\FloatBarrier}{}
\providecommand{\tcbset}[1]{}
\newcommand{\labworklayout}{}       % print only: headings of the lab-work part
\newcommand{\partbreak}{}\newcommand{\chapterbreak}{}
\ExplSyntaxOn
\NewDocumentCommand{\multiinclude}{ m O{} }
 {\clist_set:Nx \l_Chapters_clist{ #1 }
  \clist_map_inline:Nn \l_Chapters_clist { \IfFileExists{_html/##1/##1#2.tex}{\input{_html/##1/##1#2.tex}}{\InputIfFileExists{##1/##1#2}{}{}}\par}}
\ExplSyntaxOff
% \htmlinput{Interferention/Interferention}: like \input, but the fixed copy _html/<path>.tex (prepare_html.py) is read first
\newcommand{\htmlinput}[1]{\IfFileExists{_html/#1.tex}{\input{_html/#1.tex}}{\InputIfFileExists{#1}{}{\ClassWarning{LabBookHTML}{#1.tex not found}}}}

% ---- TikZ, PGFPlots and the optical-bench pictures (lava, laser, plate, ...): taken from LabBook.cls
% libraries of the print class that lie outside that part (the circuit library also brings the arrow tips '*-latex' of the pictures)
\RequirePackage{tikz}
\usetikzlibrary{decorations.pathmorphing,shadows,circuits.ee.IEC,intersections}
\LabShared{tikz}

% ---- bibliography: the biblatex setup of LabBook.cls
\RequirePackage[backend=biber, style=numeric-comp, babel=other, isbn=true, url=false, defernumbers=false]{biblatex}
\AtBeginBibliography{\small}
% lwarp's \href takes its URL unexpanded: expand the url field first
\newbibmacro{string+url}[1]{%
  \iffieldundef{url}{#1}{\begingroup\edef\x{\endgroup\noexpand\href{\thefield{url}}}\x{#1}}}
\DeclareFieldFormat{title}{\usebibmacro{string+url}{#1}}
\renewbibmacro*{begentry}{%
  \iffieldundef{note}{\undef\bbxnote}{\savefield{note}{\bbxnote}\clearfield{note}}}
\renewbibmacro*{finentry}{%
  \restorefield{note}{\bbxnote}%
  \iffieldundef{note}{\finentry}{\par\textbf{Рекомендується прочитати: }\printfield{note}\finentry}}
% lwarp opens a new HTML page for a starred \chapter* only after \ForceHTMLPage
\newcommand{\schapter}[1]{\ForceHTMLPage\chapter*{#1}\addcontentsline{toc}{chapter}{#1}}

%===============================================================================
%  The head of a lab work: goal, keywords, apparatus (as in LabBook.cls, but an HTML block)
%===============================================================================
\makeatletter
\let\@abstract\@empty
\let\@apparatusprint\@empty
\let\@keywordprint\@empty
\def\abstract#1{\gdef\@abstract{#1}}   % lwarp already defines an abstract environment: override
\def\workname{Робота}
\def\apparatusname{Обладнання}
\def\keyname{Ключові слова}
\def\keywords#1{\gdef\@keywordprint{\par\textbf{\keyname}:\ \textit{#1}\par}}
\def\apparatus#1{\gdef\@apparatusprint{\par\textbf{\apparatusname}:\ \textit{#1}\par}}
\def\work#1{}
\newcommand{\makeworktitle}{%
  \begin{BlockClass}{cb-labgoal}\textbf{Мета роботи}\par
    \@abstract\@keywordprint\@apparatusprint
  \end{BlockClass}%
  \global\let\@abstract\@empty\global\let\@keywordprint\@empty\global\let\@apparatusprint\@empty}
\makeatother
% \worktitle is used by the print class only
\DeclareRobustCommand\worktitle[1]{}

% lwarp's \nameref has no star form
\makeatletter
\AtBeginDocument{\LetLtxMacro\CB@nameref\nameref
	\renewrobustcmd*{\nameref}{\@ifstar\CB@nameref\CB@nameref}}
\makeatother

% ---- macros for MathJax (generated from mathmacros.tex by mathjax2lwarp.py) ----
% inside HTML-mode pictures '$' is active (MathJax); tikz calc ($..$) needs it to be a math shift
\begin{warpHTML}
\preto\pgfpicture{\catcode`\$=3 }
\end{warpHTML}
% \htmlpicture{file.svg}: a picture built by prepare_html.py (SVG works only in HTML mode)
\newcommand{\htmlpicture}[1]{\fbox{figure}}
\begin{warpHTML}
\renewcommand{\htmlpicture}[1]{\includegraphics{#1}}
\end{warpHTML}
\InputIfFileExists{lwarp-tikzdefs.tex}{}{}
\InputIfFileExists{lwarp-mathjax.tex}{}{\ClassWarning{LabBookHTML}{lwarp-mathjax.tex not found: formulas with your macros will be red in HTML}}
\endinput
