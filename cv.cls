%% cv.cls -- classic academic curriculum vitae (vita)
%%
%% Layout engine, fonts, page setup and the data-entry commands.
%% Look-and-feel (colors, headings, bibliography) lives in cv.sty.
%%
%% ENTRY COMMANDS (all take optional key=value pairs plus an optional
%% description in braces; the description may hold \begin{cvitemize}):
%%   \cvheader[firstname,lastname,subtitle,location,alignment]{contact lines}
%%   \edu[degree,name,location,date,thesis,advisor,gpa,link]{description}
%%   \experience[title,department,company,location,date,link]{description}
%%   \award[title,organization,amount,date]{description}
%%   \grant[title,agency,number,role,amount,date]{description}
%%   \teaching[level,course,role,date,institution,location,link]{description}
%%   \field[role,activity,who,location,length,date,link]{description}
%%   \cert[title,organization,expiration,date,link]{description}
%%   \skills[name]{content}
%%   \cvitem[date]{text}            generic row; without date = full-width
%%   \cvbib[printbibliography opts]{file.bib}
%%   \cvboldauthor{Lastname}        bold your name in bibliographies
%% Only the essentials print (date, degree/title, institution); everything else is
%% accepted but hidden unless \cvdetailstrue is set in the preamble.
%% Values containing commas or '=' must be wrapped in braces.
%% The old `layout=` key is still accepted and ignored.

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{cv}[2026/11/03 v1.8 Academic curriculum vitae class]

% pass options such as 12pt or a4paper through to the base class
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessOptions\relax
\LoadClass[11pt]{article}

%% ---------------------------------------------------------------- fonts
% Times-like serif that works with pdfLaTeX, LuaLaTeX and XeLaTeX.
%   pdfLaTeX:        T1 encoding + Times (mathptmx)
%   LuaLaTeX/XeLaTeX: Unicode TeX Gyre Termes,
%                     so em dashes, curly quotes and accents work when typed directly
\RequirePackage{iftex}
\ifPDFTeX
    \RequirePackage[T1]{fontenc}
    \RequirePackage{mathptmx}         % alternatives: charter, mathpazo, libertine
\else
    \RequirePackage{fontspec}
    \defaultfontfeatures{Ligatures=TeX}
    \setmainfont{STIXTwoText}
\fi
\RequirePackage{microtype}
% letter-spacing (microtype); XeLaTeX has none, so it just prints the text
\ifXeTeX\newcommand{\cv@ls}[2][]{#2}\else\newcommand{\cv@ls}[2][]{\textls[#1]{#2}}\fi

%% ------------------------------------------------------------ utilities
\RequirePackage{xparse}
\RequirePackage{etoolbox}
\RequirePackage{keyval}
\RequirePackage{xcolor}
\RequirePackage{enumitem}
\RequirePackage{fancyhdr}
\RequirePackage{lastpage}

%% ------------------------------------------------------------ dates
% \daterange{2020/01}{2021/03}, \formatdate{...} etc. (isodate package).
% Input format yyyy/mm/dd; months print abbreviated; range sign is an en dash.
\RequirePackage[english,num]{isodate}
\dateinputformat{tex}
\isorangesign{\textendash}
\origdate
\printdayoff
\def\month@english{%
  \ifcase\month\or
  Jan\or Feb\or Mar\or Apr\or May\or Jun\or Jul\or Aug\or Sept\or Oct\or Nov\or Dec\fi}

%% ------------------------------------------------------- page geometry
% Letter paper (use \documentclass[a4paper]{cv} for A4), 1in margins.
% Override in the preamble with \geometry{...}.
\RequirePackage[margin=1in]{geometry}
\setlength{\headheight}{14pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\newlength{\cvindent}            % indent of all section content from the margin
\setlength{\cvindent}{0.2in}      % (section headings and their rules stay flush; 0pt = no indent)
\AtBeginDocument{\raggedright\setlength{\leftskip}{\cvindent}}  % ragged right, indented content
\hfuzz=11in                      % silence overfull-box warnings for long URLs
\setcounter{secnumdepth}{0}      % headings are never numbered

%% ------------------------------------------------------------ hyperlinks
\RequirePackage[draft=false]{hyperref}
\RequirePackage{bookmark}
\IfFileExists{xurl.sty}{\RequirePackage{xurl}}{}   % allow URLs to break anywhere

%% ----------------------------------------------------------- biblatex
\RequirePackage{csquotes}
\RequirePackage[
    backend=biber,
    style=nature,     % nature, authoryear, numeric, ieee, ...
    doi=true,
    sorting=ydnt,     % year (descending), name, title
    date=year,
    maxnames=99,      % a CV lists every author
]{biblatex}

%% ------------------------------------------------- spacing and constants
\newcommand{\defaultvspacing}{2pt}      % gap between entries
\newcommand{\defaultitemvspacing}{2pt}  % gap between \cvitem rows
\newcommand{\defaulthspacing}{0.4em}    % space around \separator
\newcommand{\defaultseparator}{\textbullet}
\newcommand{\defaultbullet}{\textendash}
\newlength{\cvdatewidth}                % width of the left (date) column
\setlength{\cvdatewidth}{1.6in}
\newlength{\cvskillwidth}               % width of the \skills label column
\setlength{\cvskillwidth}{1.75in}

% Year-only dates: put \cvyearsonly in the preamble. \daterange and \printdate
% then print just the year(s): 2020--2023, 2013--, 2025--present, 2024.
% (Dates typed as plain text, e.g. {Sept 2024--Jun 2025}, are left as typed.)
\newif\ifcvyearsonly
\newcommand{\cv@setyear}[2]{%        {macro to define}{date}
    \in@{/}{#2}\ifin@\cv@@setyear#1#2/\@nil\else\def#1{#2}\fi}
\def\cv@@setyear#1#2/#3\@nil{\def#1{#2}}
% robust commands: capture the inner definitions (their names end in a space)
\expandafter\let\expandafter\cv@isodaterange\csname daterange \endcsname
\expandafter\let\expandafter\cv@isoprintdate\csname printdate \endcsname
\DeclareRobustCommand*\daterange[2]{%
    \ifcvyearsonly
        \cv@setyear\cv@ya{#1}\cv@setyear\cv@yb{#2}%
        \ifx\cv@yb\empty\cv@ya\textendash
        \else\ifx\cv@ya\cv@yb\cv@ya\else\cv@ya\textendash\cv@yb\fi\fi
    \else
        \in@{/}{#2}%
        \ifin@\cv@isodaterange{#1}{#2}%             % two real dates
        \else\cv@isoprintdate{#1}\textendash #2\fi  % open-ended: {} or {present}
    \fi}
\DeclareRobustCommand*\printdate[1]{%
    \ifcvyearsonly\cv@setyear\cv@ya{#1}\cv@ya\else\cv@isoprintdate{#1}\fi}
\newcommand{\cvyearsonly}{\cvyearsonlytrue\setlength{\cvdatewidth}{0.8in}}

\NewDocumentCommand{\separator}{O{\defaultseparator}}{%
    \hspace{\defaulthspacing}#1\hspace{\defaulthspacing}}

% bullets for entry descriptions
\newlist{cvitemize}{itemize}{1}
\setlist[cvitemize,1]{label=\defaultbullet, leftmargin=1.3em, labelsep=0.4em,
    itemsep=0pt, topsep=1pt, partopsep=0pt, parsep=0pt}

% colors that cv.sty may redefine
\definecolor{halfblack}{gray}{0.4}

%% ---------------------------------------------------------- key helpers
% \cv@defkeys{family}{key1,key2,...}  defines keys storing into \cv@family@key
\newcommand{\cv@defkeys}[2]{\forcsvlist{\cv@defkey{#1}}{#2,layout}}
\newcommand{\cv@defkey}[2]{\define@key{#1}{#2}{\csdef{cv@#1@#2}{##1}}}
\newcommand{\cv@resetkeys}[2]{\forcsvlist{\cv@resetkey{#1}}{#2}}
\newcommand{\cv@resetkey}[2]{\csdef{cv@#1@#2}{}}
\newcommand{\cv@getkeys}[3]{\cv@resetkeys{#1}{#2}\setkeys{#1}{#3}}

%% ------------------------------------------------------ vita vs. resume
% Entries print only the vita essentials (date + one plain line). Extra fields
% (location, amount, role, thesis, advisor, GPA, length, descriptions, ...) are
% accepted but ignored unless you put \cvdetailstrue in the preamble.
\newif\ifcvdetails
\cvdetailsfalse

%% ------------------------------------------------------- row primitives
% A row: date (or label) in a left column, text hanging to its right.
\newcommand{\cv@row}[2]{\cv@rowof{\cvdatewidth}{#1}{#2}}
% The left text is set in a zero-depth box, so a label that wraps onto several
% lines can never stretch the line spacing of the text beside it. If the label
% is taller than the text, the missing lines are added after the row instead.
\newcount\cv@labn
\newcommand{\cv@rowof}[3]{%             {left column width}{left text}{text}
    \setbox\z@\vbox{\hsize=\dimexpr#1-1em\relax\raggedright\noindent #2\strut\par
                    \global\cv@labn=\prevgraf}%
    \par\noindent\hangindent=#1\hangafter=1\relax
    \raisebox{0pt}[\height][0pt]{\parbox[t]{\dimexpr#1-1em\relax}{\raggedright #2\strut}}%
    \hspace{1em}#3\par
    \ifnum\cv@labn>\prevgraf
        \count@=\cv@labn \advance\count@ by -\prevgraf
        \nobreak\vskip\count@\baselineskip
    \fi}

% A full-width row with a small hanging indent.
\newcommand{\cv@plainrow}[1]{%
    \par\noindent\hangindent=1.5em\hangafter=1\relax #1\par}

% Description block, aligned with the text column.
\newcommand{\cv@body}[1]{\ifcvdetails\cv@@body{#1}\fi}
\newcommand{\cv@@body}[1]{%
    \ifblank{#1}{}{%
        \begin{list}{}{%
            \setlength{\leftmargin}{\cvdatewidth}\setlength{\rightmargin}{0pt}%
            \setlength{\labelwidth}{0pt}\setlength{\labelsep}{0pt}%
            \setlength{\itemindent}{0pt}\setlength{\listparindent}{0pt}%
            \setlength{\topsep}{1pt}\setlength{\partopsep}{0pt}%
            \setlength{\parsep}{0pt}\setlength{\itemsep}{0pt}}%
        \item[] #1
        \end{list}}}

% Comma-joined fields: skips empty ones, adds ", " between non-empty ones.
\newif\ifcv@needsep
\newcommand{\cv@sep}{,\space}
\newcommand{\cv@part}[3][\cv@sep]{%      [separator]{key}{formatting command}
    \ifcsempty{#2}{}{\ifcv@needsep #1\fi #3{\csuse{#2}}\cv@needseptrue}}
\newcommand{\cv@linkpart}[2]{%           {text key}{link key}
    \ifcsempty{#1}{}{%
        \ifcv@needsep\cv@sep\fi
        \ifcvdetails\ifcsempty{#2}{\csuse{#1}}{%
            \edef\cv@tmpurl{\csuse{#2}}\href{\cv@tmpurl}{\csuse{#1}}}\else\csuse{#1}\fi%
        \cv@needseptrue}}
\newcommand{\cv@paren}[1]{(#1)}
\newcommand{\cv@brack}[1]{[#1]}
\newcommand{\cv@dlinkpart}[2]{\ifcvdetails\cv@linkpart{#1}{#2}\fi}
\newcommand{\cv@dpart}[3][\cv@sep]{\ifcvdetails\cv@part[#1]{#2}{#3}\fi}

%% -------------------------------------------------------------- header
\cv@defkeys{cvheader}{alignment,firstname,lastname,subtitle,location}

\NewDocumentCommand{\cvheader}{O{} +m}{%
    \cv@resetkeys{cvheader}{firstname,lastname,subtitle,location}%
    \csdef{cv@cvheader@alignment}{c}%
    \setkeys{cvheader}{#1}%
    \protected@xdef\cv@fullname{\csuse{cv@cvheader@firstname}\space\csuse{cv@cvheader@lastname}}%
    \hypersetup{pdfauthor={\cv@fullname}, pdftitle={\cv@fullname\space -- Curriculum Vitae}}%
    \let\cv@alignmacro\centering
    \ifcsstring{cv@cvheader@alignment}{l}{\let\cv@alignmacro\raggedright}{}%
    \ifcsstring{cv@cvheader@alignment}{r}{\let\cv@alignmacro\raggedleft}{}%
    \begingroup
        \cv@alignmacro
        {\LARGE\bfseries\cv@fullname\par}%
        \ifcsempty{cv@cvheader@subtitle}{}{\vspace{2pt}{\normalsize\cv@ls[80]{\MakeUppercase{\csuse{cv@cvheader@subtitle}}}\par}}%
        \ifcsempty{cv@cvheader@location}{}{\vspace{5pt}\csuse{cv@cvheader@location}\par}%
        \vspace{3pt}{\small #2\par}%
    \endgroup
    \vspace{4pt}}

\NewDocumentCommand{\cvheaderlink}{m m o}{%   {url}{text}[icon]
    \IfNoValueTF{#3}{\href{#1}{#2}}{\href{#1}{#3~#2}}}

%% ------------------------------------------------------------ education
\cv@defkeys{edu}{degree,name,location,date,thesis,advisor,gpa,link}

\newcommand{\cv@thesis}[1]{Thesis: \textit{#1}}
\newcommand{\cv@advisor}[1]{Advisor: #1}
\newcommand{\cv@gpa}[1]{GPA: #1}
% first line: GPA only (hidden unless \cvdetailstrue, like the other extras)
\newcommand{\cv@eduextra}{%
    \cv@dpart{cv@edu@gpa}{\cv@gpa}}

% second line: thesis and/or advisor, under the degree and university
\newcommand{\cv@eduthesisrow}{%
    \cv@row{}{%
        \cv@needsepfalse
        \cv@part{cv@edu@thesis}{\cv@thesis}%
        \cv@part{cv@edu@advisor}{\cv@advisor}}}
\newcommand{\cv@eduthesisline}{%
    \ifcsempty{cv@edu@thesis}%
        {\ifcsempty{cv@edu@advisor}{}{\cv@eduthesisrow}}%
        {\cv@eduthesisrow}}

\NewDocumentCommand{\edu}{O{} +G{}}{%
    \cv@getkeys{edu}{degree,name,location,date,thesis,advisor,gpa,link}{#1}%
    \cv@row{\csuse{cv@edu@date}}{%
        \cv@needsepfalse
        \cv@part{cv@edu@degree}{\@firstofone}%
        \cv@linkpart{cv@edu@name}{cv@edu@link}%
        \cv@dpart{cv@edu@location}{\@firstofone}%
        \cv@eduextra}%
    \cv@eduthesisline
    \cv@body{#2}%
    \addvspace{\defaultvspacing}}

%% ----------------------------------------------------------- experience
\cv@defkeys{experience}{title,department,company,location,date,link}

\NewDocumentCommand{\experience}{O{} +G{}}{%
    \cv@getkeys{experience}{title,department,company,location,date,link}{#1}%
    \cv@row{\csuse{cv@experience@date}}{%
        \cv@needsepfalse
        \cv@part{cv@experience@title}{\@firstofone}%
        \cv@dpart{cv@experience@department}{\@firstofone}%
        \cv@linkpart{cv@experience@company}{cv@experience@link}%
        \cv@dpart{cv@experience@location}{\@firstofone}}%
    \cv@body{#2}%
    \addvspace{\defaultvspacing}}

%% ------------------------------------------------------------- awards
\cv@defkeys{award}{title,organization,amount,date}

\NewDocumentCommand{\award}{O{} +G{}}{%
    \cv@getkeys{award}{title,organization,amount,date}{#1}%
    \cv@row{\csuse{cv@award@date}}{%
        \cv@needsepfalse
        \cv@part{cv@award@title}{\@firstofone}%
        \cv@part{cv@award@organization}{\@firstofone}%
        \cv@part[~]{cv@award@amount}{\cv@brack}}%
    \cv@body{#2}%
    \addvspace{\defaultvspacing}}

%% ------------------------------------------------------------- grants
\cv@defkeys{grant}{title,agency,number,role,amount,date}

\NewDocumentCommand{\grant}{O{} +G{}}{%
    \cv@getkeys{grant}{title,agency,number,role,amount,date}{#1}%
    \cv@row{\csuse{cv@grant@date}}{%
        \cv@needsepfalse
        \cv@part{cv@grant@title}{\@firstofone}%
        \cv@part{cv@grant@agency}{\@firstofone}%
        \cv@dpart[~]{cv@grant@number}{\cv@paren}%
        \cv@dpart{cv@grant@role}{\@firstofone}%
        \cv@dpart{cv@grant@amount}{\@firstofone}}%
    \cv@body{#2}%
    \addvspace{\defaultvspacing}}

%% ----------------------------------------------------------- teaching
% Billen-style: courses grouped under a level label in the left column,
% terms in parentheses after the course.
%   \teaching[level={Undergraduate}, course={GEL 50: Physical Geology},
%             role={TA}, date={Fall 2024, Winter 2025}]{optional bullets}
% The level label prints only when it changes, so keep same-level courses
% together. Institution, location, link and the braced description show
% only with \cvdetailstrue.
\cv@defkeys{teaching}{level,course,role,institution,location,date,link}
\gdef\cv@lastlevel{}

\NewDocumentCommand{\teaching}{O{} +G{}}{%
    \cv@getkeys{teaching}{level,course,role,institution,location,date,link}{#1}%
    \edef\cv@curlevel{\csuse{cv@teaching@level}}%
    \ifdefequal{\cv@curlevel}{\cv@lastlevel}{%
        \def\cv@levellabel{}%
    }{%
        \ifdefempty{\cv@lastlevel}{}{\addvspace{4pt}}%
        \def\cv@levellabel{\cv@curlevel}%
        \global\let\cv@lastlevel\cv@curlevel
    }%
    \cv@row{\cv@levellabel}{%
        \cv@needsepfalse
        \cv@part{cv@teaching@course}{\@firstofone}%
        \cv@part{cv@teaching@role}{\@firstofone}%
        \cv@dlinkpart{cv@teaching@institution}{cv@teaching@link}%
        \cv@dpart{cv@teaching@location}{\@firstofone}%
        \cv@part[~]{cv@teaching@date}{\cv@paren}}%
    \cv@body{#2}%
    \addvspace{\defaultitemvspacing}}

%% ------------------------------------------------------ field experience
\cv@defkeys{field}{role,activity,who,location,length,date,link}

\NewDocumentCommand{\field}{O{} +G{}}{%
    \cv@getkeys{field}{role,activity,who,location,length,date,link}{#1}%
    \cv@row{\csuse{cv@field@date}}{%
        \cv@needsepfalse
        \cv@part{cv@field@role}{\@firstofone}%
        \cv@part{cv@field@activity}{\@firstofone}%
        \cv@linkpart{cv@field@who}{cv@field@link}%
        \cv@dpart{cv@field@location}{\@firstofone}%
        \cv@dpart[~]{cv@field@length}{\cv@paren}}%
    \cv@body{#2}%
    \addvspace{\defaultvspacing}}

%% ------------------------------------------------------ certifications
\cv@defkeys{certification}{title,organization,expiration,date,link}

\NewDocumentCommand{\cert}{O{} +G{}}{%
    \cv@getkeys{certification}{title,organization,expiration,date,link}{#1}%
    \cv@row{\csuse{cv@certification@date}}{%
        \cv@needsepfalse
        \cv@part{cv@certification@title}{\@firstofone}%
        \cv@linkpart{cv@certification@organization}{cv@certification@link}%
        \ifcvdetails\ifcsempty{cv@certification@expiration}{}{\space(Expires \csuse{cv@certification@expiration})}\fi}%
    \cv@body{#2}%
    \addvspace{\defaultvspacing}}

%% -------------------------------------------------------------- skills
\cv@defkeys{skills}{name}

% The label column is at least \cvskillwidth, and grows to fit the longest
% label (measured on the previous run and stored in the .aux file), so labels
% never wrap. The first compile uses \cvskillwidth; the second is exact.
\newlength{\cv@skillrun}
\newlength{\cv@skillw}
\newlength{\cv@tmpw}
\providecommand{\cv@skillmax}{0pt}
\AtEndDocument{\immediate\write\@auxout{\string\gdef\string\cv@skillmax{\the\cv@skillrun}}}

\NewDocumentCommand{\skills}{O{} +G{}}{%
    \cv@getkeys{skills}{name}{#1}%
    \settowidth{\cv@tmpw}{\csuse{cv@skills@name}}%
    \ifdim\cv@tmpw>\cv@skillrun\global\cv@skillrun=\cv@tmpw\fi
    \setlength{\cv@skillw}{\cvskillwidth}%
    \ifdim\dimexpr\cv@skillmax+1.5em\relax>\cv@skillw
        \setlength{\cv@skillw}{\dimexpr\cv@skillmax+1.5em\relax}\fi
    \cv@rowof{\cv@skillw}{\csuse{cv@skills@name}}{#2}%
    \addvspace{\defaultitemvspacing}}

%% ----------------------------------------------------- generic list row
\cv@defkeys{cvitem}{date}

\NewDocumentCommand{\cvitem}{O{} +G{}}{%
    \cv@getkeys{cvitem}{date}{#1}%
    \ifcsempty{cv@cvitem@date}{\cv@plainrow{#2}}{\cv@row{\csuse{cv@cvitem@date}}{#2}}%
    \addvspace{\defaultitemvspacing}}

%% ------------------------------------------------------- bibliography
% One bibliography block per file, with optional \printbibliography filters,
% e.g. \cvbib[keyword=report]{Publications.bib}  or  \cvbib[notkeyword=report]{Publications.bib}
\NewDocumentCommand{\cvbib}{O{} m}{%
    \begin{refsection}[#2]\nocite{*}%
    \printbibliography[heading=none,#1]%
    \end{refsection}}

% Bold your last name in every author list.
\newcommand{\cvboldauthor}[1]{%
    \DeclareSourcemap{\maps[datatype=bibtex]{\map{%
        \step[fieldsource=author,
              match=\regexp{(.*?)(#1)(.*)},
              replace=\regexp{$1\\textbf{$2}$3}]}}}}

%% --------------------------------------------------------- page footer
% Name, "Page X of Y" and revision date on every page.
% \AtBeginDocument{%
%     \pagestyle{fancy}\fancyhf{}%
%     \renewcommand{\headrulewidth}{0pt}\renewcommand{\footrulewidth}{0pt}%
%     \fancyfoot[L]{\footnotesize\color{black!65}\cv@fullname}%
%     \fancyfoot[C]{\footnotesize\color{black!65}Page \thepage\ of \pageref*{LastPage}}%
%     \fancyfoot[R]{\footnotesize\color{black!65}Updated \today}}
% \providecommand{\cv@fullname}{}

% % kept so old files calling it still compile (the footer now shows the date)
% \newcommand{\lastupdated}{}