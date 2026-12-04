part of 'campus_catalog.dart';

const campusCoursework = <String, ({CampusCopy first, CampusCopy second, CampusCopy classroom})>{
  'ARHU101': (
    first: ("Underline three words that support one reading.", "为一句话标出三处证据"),
    second: ("Draft a second plausible reading.", "写出另一种合理读法"),
    classroom: ("Only at the end of the letter do we learn who wrote it. We reread the greeting. It sounds different now.", "读到信末才告诉我们写信人是谁。再读第一段，那句客气话听着完全变了。"),
  ),
  'ARHU102': (
    first: ("Note three moments that invite misreading.", "记录三处引起误读之处"),
    second: ("Compare two versions of one scene.", "对比同一场景的两个版本"),
    classroom: ("We watch the same hallway twice, first with footsteps, then with a lunch bell. We come up with two different stories.", "同一段走廊镜头放两遍。第一遍配脚步声，第二遍换成了午休铃。我们猜出了两个完全不同的故事。"),
  ),
  'BIOL110': (
    first: ("Sketch the four mitotic phases and label the chromosome count in each", "画出有丝分裂四个时期并标出染色体数"),
    second: ("Record the structural differences between animal and plant cells under the microscope", "在显微镜下记录动、植物细胞结构的异同"),
    classroom: ("At my turn with the onion slide all I see is white. A small turn of the focus knob brings the cell walls into view.", "先让我们认显微镜下的洋葱细胞。轮到我时只看见一片白。老师帮我把焦距调回来，细胞壁一下就清楚了。"),
  ),
  'CCORE101': (
    first: ("Draw one trade route and mark its origin", "画一条贸易路线并标出起点"),
    second: ("Check one claim against two data points", "用两个数据核对同一说法"),
    classroom: ("We trace the tea on an old port manifest. Before long our pencil lines have crossed the edge of the textbook map.", "投影上是一张老港口的货单。我们沿着茶叶的去向画线，很快就画出了课本地图的边界。"),
  ),
  'CCORE201': (
    first: ("Compare the denominators in two health surveys", "对照两张健康调查图的分母"),
    second: ("Add evidence to the group’s water-use proposal", "给小组的用水方案补一条证据"),
    classroom: ("We guess what two health charts show with their titles covered. One counts people, the other shows proportions. A few raised hands quietly go down.", "先遮住两张健康调查图的标题让我们猜。揭开一看，一张统计人数，一张统计比例。刚才举手的人又把手放下了。"),
  ),
  'CCORE202': (
    first: ("Write one reason for a classmate’s opposing view", "替讨论里持反对意见的同学写一句理由"),
    second: ("Add an affected person’s view to the proposal", "给小组提案补上受影响者的意见"),
    classroom: ("Halfway through a debate on dining hall queues we swap sides. I’ve just argued for someone rushing to class. Now I speak for someone who’s waited ten minutes.", "讨论食堂该怎么排队时让两组交换立场。我才替赶着上课的人说完，又得想想已经排了十分钟的同学。"),
  ),
  'CHEM110': (
    first: ("Balance the equation for Fe burning in O₂ and mark the oxidation-state changes", "配平 Fe 在氧气中燃烧的方程式并标出氧化态变化"),
    second: ("Calculate the pH of 0.10 mol/L acetic acid, given Ka=1.8×10⁻⁵", "计算 0.10 mol/L 醋酸溶液的 pH，已知 Ka=1.8×10⁻⁵"),
    classroom: ("A sheet of white paper goes under our flask. Now I can see the faint pink my lab partner kept talking about.", "做滴定时把一张白纸垫到瓶底。我这才看清同桌一直说的那点淡粉色。"),
  ),
  'CS101': (
    first: ("Write a loop that sums the integers 1 to 100 and prints the result", "用循环求 1 到 100 的整数和并打印结果"),
    second: ("Use binary search on a sorted array and count the number of comparisons", "用二分查找在一个已排序数组中找目标值并数比较次数"),
    classroom: ("We guess what a loop will print. I’m one short, so we run just the last iteration together.", "让我们猜循环最后会打印什么。我少算了一次。老师把最后一轮单独跑给我看。"),
  ),
  'CS201': (
    first: ("Write a linked-list length function that traverses once.", "写链表长度函数，只遍历一次"),
    second: ("Trace quicksort's swaps on [3,1,2].", "追踪快速排序处理[3,1,2]的交换"),
    classroom: ("Three people lend their meal cards for a queue. First card handed in, first card back.", "讲队列时借了前排的三张饭卡。谁的先交上去，谁的就先拿回来。"),
  ),
  'CS203': (
    first: ("Draw the 3-vertex K3 graph and give its degrees.", "画出三人握手的异或图并说明度数"),
    second: ("Verify De Morgan's law with a truth table.", "用真值表验证De Morgan定律"),
    classroom: ("Two lines into a proof someone has a counterexample. They get half the board, and we hunt for the gap together.", "证明刚写了两行就有人举反例。老师给他腾了半块黑板，全班顺着那个例子找漏洞。"),
  ),
  'CS204': (
    first: ("Draw a two-level decision tree", "画一个两层的决策树"),
    second: ("Write a heuristic and mark whether it is admissible", "写出启发式函数并标出可采纳性"),
    classroom: ("Two groups get the same maze. By the time we find the exit, the other group is counting the steps each search took.", "同一张走迷宫的图分给两组。我们找到了出口，隔壁组已经在数谁少走了几步。"),
  ),
  'CS205': (
    first: ("Compute 0x1F shifted left by two bits.", "手算0x1F左移两位后的结果"),
    second: ("Represent −5 in two's complement and write its bit pattern.", "用补码表示-5并写出其位模式"),
    classroom: ("We split an integer into bytes. The numbers look backwards on the projector until someone remembers little-endian order.", "拆开一个整数让我们认字节。投影上那串数倒过来才对，前排终于有人想起了小端序。"),
  ),
  'CS208': (
    first: ("Compute the perspective coordinates of one point by hand", "手算一个点的透视投影坐标"),
    second: ("Write one transform that turns the view toward the east", "写出一条把视线转向东边的变换"),
    classroom: ("One light goes off as we rotate the teapot model. Watching its spout makes it easier to follow the highlight.", "转茶壶模型时故意关掉一盏灯。大家盯着壶嘴，这才看出高光一直在跟谁走。"),
  ),
  'CS303': (
    first: ("Write one search intent for each of three queries", "为三个查询词各写一种意图"),
    second: ("Compute a term's TF-IDF and write it beside the box", "计算某词的TF-IDF并写在格子旁"),
    classroom: ("We all search for one word and swap results. It takes a while to agree where the result we’d actually click should rank.", "让全班搜同一个词，再交换结果。最想点开的那条到底该排第几，我们争了好一会儿。"),
  ),
  'CS306': (
    first: ("Trace three processes in a round-robin queue", "排出三个进程轮转的顺序"),
    second: ("Mark where two threads wait for the same lock", "标出两条线程等待同一把锁的位置"),
    classroom: ("Three of us line up. Say one sentence, then head to the back. By my second turn, round-robin scheduling makes sense.", "叫三位同学排成队。一人说一句就去队尾。等轮到我第二次开口，时间片轮转已经讲明白了。"),
  ),
  'CS307': (
    first: ("Draw a class diagram for the checkout module", "画出下单模块的类图"),
    second: ("Write three edge-case tests for price calculation", "给价格计算写三个边界测试"),
    classroom: ("We pick a function name our partners couldn’t decipher. After renaming it, we swap code again. This time nobody has to shout an explanation.", "挑一个连同桌都看不懂的函数名。改完再交换代码，这次谁也不用隔着桌子喊解释。"),
  ),
  'CS308': (
    first: ("Derive an upper bound on merge-sort comparisons.", "用分治推导归并排序的比较次数上界"),
    second: ("Mark Dijkstra's nearest vertex in each round.", "在图中标出Dijkstra每轮的最近点"),
    classroom: ("We time two sorts. The group that wins on tiny arrays quietly redraws its graph when the inputs grow.", "让我们带着秒表比两种排序。小数组先跑完的那组扩大输入后安静地重画了图。"),
  ),
  'CS309': (
    first: ("Compute MSE over three samples", "计算三个样本的均方误差"),
    second: ("Work out one gradient-descent step by hand", "手算一次梯度下降更新"),
    classroom: ("Our model gets a perfect score. Asked where the test set came from, we scroll up one cell and redo the split.", "模型第一次拿了满分。老师问测试集从哪儿来的。我们翻到前一格代码，默默重分了一次数据。"),
  ),
  'CS310': (
    first: ("Write the primary and foreign keys for a student table", "写出一个学生表的主键与外键"),
    second: ("Mark the redundant fields in two enrollment rows", "给两行选课数据标注冗余字段"),
    classroom: ("We join two lost-property tables. One missing condition gives a cafeteria umbrella seventeen owners.", "用失物招领表讲连接查询。少写一个条件，食堂里捡到的伞突然有了十七个主人。"),
  ),
  'CS311': (
    first: ("Label the application-layer header fields of one web request", "为一个网页请求标出应用层头字段"),
    second: ("Sketch the packet order of one TCP three-way handshake", "画出一次TCP三次握手的报文顺序"),
    classroom: ("The front row sends slips and the back row sends acknowledgments. One slip goes missing in the middle. We get to watch a retransmission.", "前排负责发纸条，后排负责回执。中间少传了一张，我们第一次亲眼看见了重传。"),
  ),
  'CS320': (
    first: ("List three injectable failure points", "列出三处可注入的故障"),
    second: ("Sketch a fault tree for the login flow", "给登录流程写故障树"),
    classroom: ("We hand our fixed program to a classmate. The first thing they click is Cancel. That path goes straight onto our test list.", "把刚修好的程序交给同桌试。对方第一下就点了取消。我们这才想起测这条路径。"),
  ),
  'CS401': (
    first: ("Write one replica-count trade-off for a website", "为一个网站写出一份副本数的取舍"),
    second: ("Decide whether billing fits a single region", "判断装订一份账单能否放进同一区域"),
    classroom: ("We divide a queue among three service stations on the board. Erase one station and the other two lines start growing.", "画三个服务站让大家分流。擦掉其中一个以后，剩下两队眼看着就排长了。"),
  ),
  'CS403': (
    first: ("Build a postfix expression evaluator", "写一个后缀表达式求值器"),
    second: ("Sketch the AST for a while loop", "画出while循环的抽象语法树"),
    classroom: ("We draw trees for an expression with parentheses. Two trees give two answers, which settles what to discuss about precedence.", "拿一句带括号的表达式让我们画树。两棵树算出了两个数，正好拿来讲优先级。"),
  ),
  'CS404': (
    first: ("Write the carry delay of one adder", "写出一个加法器的进位延迟"),
    second: ("Label the registers and buses in the fetch stage", "为取指阶段标出寄存器和总线"),
    classroom: ("There’s an empty cycle in the pipeline diagram. We have to find the instruction waiting for data before the next line goes up.", "流水线图里空着一拍。老师等到我们说出哪条指令还在等数据才往下画。"),
  ),
  'CS405': (
    first: ("Write the three steps for reading one sensor in the main loop", "为主循环写出读取一个传感器的三步"),
    second: ("State who clears the flag for one interrupt", "为一个中断服务写清谁清标志位"),
    classroom: ("We wire a button to the board. One light press registers three times. Nobody needs a reminder about debouncing after that.", "给板子接上按钮。轻轻按了一次，屏幕上的计数跳了三下。去抖这两个字再也不用背了。"),
  ),
  'CS406': (
    first: ("Check De Morgan's law with a truth table", "用真值表验证德摩根律"),
    second: ("Negate the sentence 'all students pass'", "写出“所有学生及格”的否定"),
    classroom: ("We write a safety property for an elevator. The next group changes a single initial condition and finds a counterexample.", "让我们替电梯写一条安全约束。隔壁组只改了一个初始条件就找到反例。"),
  ),
  'EAP101A': (
    first: ("Interview a classmate about the languages they use at home and in class. Summarize one difference in English.", "问一位同学在家和在课堂上分别使用哪些语言。用英语写一段话说明其中一个差别。"),
    second: ("Quote one line from the interview and explain when the speaker switches languages.", "从访谈中选一句原话，解释受访者通常在什么情况下切换语言。"),
    classroom: ("We talk about the languages we speak at home. A classmate slips into dialect halfway through, and the teacher asks him to keep that line in his draft.", "上课聊大家在家怎么说话。有人讲到一半换了方言，老师请他把那句原话也留在稿子里。"),
  ),
  'EAP101B': (
    first: ("Compare two learners’ reasons for learning a language. Give one example from each account.", "比较两位学习者学外语的原因，各从他们的讲述中选一个例子。"),
    second: ("Revise a paragraph about your motivation for learning English using peer feedback.", "根据同伴的意见，修改一段关于自己为什么学英语的短文。"),
    classroom: ("We put an interview next to our summary. On the third line the interviewee stops us. “I sounded less sure than that.”", "把访谈原话和我们写的摘要并排投出来。读到第三行，受访的同学说：「这句我当时没那么肯定。」"),
  ),
  'EAP102A': (
    first: ("Copy three class notes and label each source", "抄写三句课堂笔记并标注来源"),
    second: ("Describe one small cultural moment in two sentences", "用两句描述一件文化小事"),
    classroom: ("We start with how we welcome guests in our dorms. Four people give four answers, and each of us chooses one for our field notes.", "拿宿舍里怎么招呼客人当例子。教室里四个人说了四种做法，我们各挑了一种写进观察笔记。"),
  ),
  'EAP102B': (
    first: ("Rewrite the first sentence of one paragraph", "改写一段段落的首句"),
    second: ("List three contrasts and write one line for each", "列出三个对比点并各写一句"),
    classroom: ("We read field notes to someone who missed the event. My partner’s first question points straight to the context I left out.", "请我们给没参加过活动的人读一段现场笔记。同桌问的第一句话正好是我稿子里漏掉的背景。"),
  ),
  'ECON101': (
    first: ("Compare two incentive schemes.", "比较两种激励方案"),
    second: ("Sketch a graph of a price ceiling.", "画出一条价格上限曲线"),
    classroom: ("We vote on whether we’d still buy milk tea after a price rise. Then comes the next question. “What if the place next door raises its price too?”", "问奶茶涨价一块还会不会买。全班举完手，她又追问：「那隔壁店也涨呢？」"),
  ),
  'ELECTIVE': (
    first: ("Write a 300-word reading note.", "写一段300字读书笔记"),
    second: ("Close-read one chosen passage.", "选一段文字做细读"),
    classroom: ("We each pick one line from the reading to ask about. A single page takes the discussion in several directions.", "讨论前请每人从材料里挑一句最想问的话。同一页纸给我们问出了好几个方向。"),
  ),
  'IS205': (
    first: ("Turn a popular science claim into a testable hypothesis", "为一条通俗科学说法写出它的可检验假设"),
    second: ("State the paper's conclusion and its missing evidence in four sentences", "用四句话列出论文的结论与它缺少的证据"),
    classroom: ("Reading a journal article, the professor paused at the methods section, circled the sample size and control group, and had students flip to the results to find the matching numbers.", "读期刊文章时，教授停在方法那一节，把样本量和对照组设置圈出来，让学生翻到结果部分找对应的数字。"),
  ),
  'MATH101': (
    first: ("Find the stationary points of f(x)=x³−3x and classify where it increases or decreases", "求 f(x)=x³−3x 的驻点并判断增减"),
    second: ("Estimate the integral of x² on [0, 2] using four equal rectangles and their left endpoints.", "把区间 [0, 2] 四等分，用左端点矩形估算 x² 在这段区间上的积分。"),
    classroom: ("We pick the steepest stretch in a photo of a ramp, then zoom in on it to talk about slope.", "先在坡道照片上比哪一段最陡。等大家指完，再把那截坡道放大来看斜率。"),
  ),
  'MATH105': (
    first: ("Find a so that f(x) = ax + 1 for x < 2 and f(x) = 7 otherwise is continuous at 2.", "当 x < 2 时 f(x) = ax + 1，其余时候 f(x) = 7。求使函数在 x = 2 处连续的 a。"),
    second: ("Find the local maxima and minima of f(x) = x³ − 3x using its derivative.", "求 f(x) = x³ − 3x 的导数，再判断它在哪些点取得极大值或极小值。"),
    classroom: ("We compare the values on either side of a break in a graph. The instructor asks what value would fill the gap.", "老师在黑板上画了一个有缺口的函数图像。我们先算左右极限，再讨论缺口处该填什么值。"),
  ),
  'MATH201': (
    first: ("Sketch the tangent plane to f(x,y)=x²y at (1,2).", "画出函数f(x,y)=x²y在点(1,2)切平面"),
    second: ("Use a directional derivative to find the rate along (1,1).", "用方向导数求沿向量(1,1)增长率"),
    classroom: ("We sketch routes up a contour map. The most direct way to the top turns out to be the steepest.", "带来一张等高线图。我们各画一条上山的路，走得最直的那条刚好也是最累的。"),
  ),
  'MATH202': (
    first: ("Give two 3×3 matrices where AB ≠ BA.", "举两个三阶矩阵说明AB与BA不相等"),
    second: ("Find the eigenvalues of A and their eigenvectors.", "求矩阵A的特征值与对应特征向量"),
    classroom: ("Two arrows stay put on the graph paper. When we change basis, the coordinates beside them both change.", "在方格纸上画了两个箭头。换一组基底后箭头还在原位，旁边那两个坐标已经全变了。"),
  ),
  'MATH203': (
    first: ("Prove continuity from the limit definition", "用极限定义证明连续性"),
    second: ("Integrate xe^x by parts", "写出∫xeˣdx的分部积分"),
    classroom: ("Groups get the same limit with different error tolerances. Swapping drafts shows us why the neighborhood has to change.", "每组拿到同一个极限和不同的误差要求。交换草稿以后才看清为什么邻域得跟着变。"),
  ),
  'MATH206': (
    first: ("Find the distribution of the sum of two dice.", "投两枚骰子求点数之和的分布"),
    second: ("Rewrite a Bayes problem using conditional probability.", "用条件概率改写贝叶斯公式题"),
    classroom: ("A bag of colored beans goes around. The back row wants one thing settled before calculating. Do we put the first handful back?", "装着不同颜色豆子的袋子沿桌传。第一把抓完要不要放回去，后排坚持先问清楚再算。"),
  ),
  'MATH301': (
    first: ("List all outcomes in the sample space", "列出样本空间的全部结果"),
    second: ("Compute the probability of the union", "写出并集事件的概率"),
    classroom: ("Two rows toss coins. Some people see the first result and some only know the rules. We write down exactly what each person knows.", "让相邻两排各掷一回硬币。有人知道前排的结果，有人只知道规则。大家把各自掌握的信息先写下来。"),
  ),
  'MATH302': (
    first: ("Run Newton's method for √2 and list three iterations.", "用牛顿法求√2并列出三次迭代"),
    second: ("Compare midpoint and trapezoid rules on one integral.", "对比中点法与梯形法算同一积分"),
    classroom: ("We halve the precision in an iteration. The first few rows still match. Scroll down and the columns have drifted apart.", "把迭代程序的小数位砍掉一半。头几行还对得上，往下一拖，两列数字就越走越远了。"),
  ),
  'MATH303': (
    first: ("Find the explicit solution to y'' + y = 0", "求 y''+y=0 的显式解"),
    second: ("Sketch the phase-plane trajectory of that solution", "画出该解的相图轨迹"),
    classroom: ("Three initial conditions go into the same equation. We guess where the paths head before the phase portrait appears.", "同一个方程试三组初值。老师先让我们猜轨迹往哪儿走，再把相图投出来。"),
  ),
  'MATH306': (
    first: ("Find quadratic residues mod 11", "用模11找二次剩余"),
    second: ("Test Fermat's little theorem mod 17", "验证费马小定理于模17"),
    classroom: ("There’s a huge power on the board. While we reach for calculators, the front row is asked to list the first six remainders.", "黑板上只留了一个很大的幂。大家还在按计算器，他已经让第一排把前六个余数写出来了。"),
  ),
  'MATH307': (
    first: ("Split 1/(z² − 1) into partial fractions", "把 1/(z²−1) 拆成部分分式"),
    second: ("Confirm that z = 1 is a simple pole", "确认 z=1 是简单极点"),
    classroom: ("We draw a small grid in the complex plane and look at its image under a conformal map. The lines bend, but the angles are recognizable.", "让我们在复平面上描一个小方格，再看映射后的图。格子弯了，交角却还认得出来。"),
  ),
  'MATH308': (
    first: ("Write down the supremum on a closed interval", "写出闭区间上的上确界"),
    second: ("Give an example whose infimum is not attained", "举一个下确界达不到的例子"),
    classroom: ("Whenever someone says “close enough,” they get the chalk. It takes me two lines to spell out what I meant.", "每次有人说「足够接近」就把粉笔递过去。轮到我时才发现这四个字得写两行才讲得清。"),
  ),
  'MATH317': (
    first: ("Price a European option on a binomial tree", "用二叉树给欧式期权定价"),
    second: ("Compute annualized volatility of log returns", "计算对数收益的年化波动率"),
    classroom: ("We lay two return plots over each other. The averages are close. It’s the bad days that make us hesitate.", "把两种投资的收益图叠在一起。均值差不多，我们真正犹豫的是下跌的那几天。"),
  ),
  'MATH401': (
    first: ("Write the nonzero multiplication group mod 7", "写出模 7 的非零乘法群"),
    second: ("List the order of each element in it", "列出其中每个元素的阶"),
    classroom: ("We number the corners of a paper square. Flip then turn, or turn then flip, and the labels end up in different places.", "让我们给正方形的四个角编号。先翻再转和先转再翻，手里的纸到了两个不同的位置。"),
  ),
  'MATH403': (
    first: ("Check that u = sin(x − t) is a solution", "检验 u=sin(x−t) 为解"),
    second: ("Draw the sum of two initial wave profiles", "画出两组初始波的叠加"),
    classroom: ("We change the temperatures at both ends of a bar and replay the heat simulation. This time the back row predicts the final profile.", "把金属条两端的温度换掉再放一次热传导动画。后排这回猜中了最后的温度曲线。"),
  ),
  'MATH404': (
    first: ("Simulate first-passage times of a 1D walk", "模拟一维随机游走首达时"),
    second: ("Verify Itô's lemma for f equal to x squared", "验证伊藤引理对f等于x平方"),
    classroom: ("Everyone simulates a day at the cafeteria. Let a counter slow down once in a while and the lunch queue stretches surprisingly far.", "全班各模拟一天的食堂队伍。一个窗口偶尔慢一点，午饭高峰的队尾就拖出去老远。"),
  ),
  'MATH405': (
    first: ("Derive the closed form for ridge regression", "推导岭回归的闭式解"),
    second: ("Prove that the L2 norm is convex", "证明L2范数的凸性"),
    classroom: ("We take a campus photograph apart as a matrix. As singular values go back in, we guess when the library will become recognizable.", "把一张校园照片拆成矩阵。我们逐个加回奇异值，赌第几个开始能认出图书馆。"),
  ),
  'MATH406': (
    first: ("Model one-sided print usage exponentially", "给单面打印用量建指数模型"),
    second: ("Fit the parameters from the data points", "用数据点拟合确定参数"),
    classroom: ("We model the shuttle wait. The calculation goes quickly until someone asks what we’ll do with rainy days.", "拿校车候车时间做模型。我们算得挺快，直到有人问下雨天的数据该放哪儿。"),
  ),
  'MATH407': (
    first: ("Find the horizon in the Schwarzschild metric", "求史瓦西度规的视界"),
    second: ("Compute the redshift factor for a static observer", "计算静态观测者的红移因子"),
    classroom: ("We compare clocks along two paths. The spacetime diagram makes more sense once we trace each worldline ourselves.", "画两条走法让我们比较钟面读数。同一张时空图，先把各自的世界线指出来就好懂多了。"),
  ),
  'MATH408': (
    first: ("Compute the Gaussian curvature of a sphere", "计算球面高斯曲率"),
    second: ("Derive the geodesic equations on a cylinder", "求圆柱面测地线方程"),
    classroom: ("We trace the straightest paths we can on a sphere. Two routes starting on the equator meet again at the pole.", "让我们沿球面画一条尽量直的路。两个人从赤道出发，到北极竟然又碰上了。"),
  ),
  'MATH409': (
    first: ("Show that an open disk is an open set", "说明开圆盘是开集"),
    second: ("Construct a ray meeting it in two points", "给出一条相交于两点的射线"),
    classroom: ("Each group gets a loop of string. We make six shapes and work out which can turn into each other without cutting.", "每组一根绳圈。桌上摆出六种形状，大家得说清哪些能在不剪断的情况下互相变过去。"),
  ),
  'MATH411': (
    first: ("Simulate ten price paths and compare their endpoints", "模拟十条价格路径并比较终点"),
    second: ("Price a European call with two step sizes", "用两种步长为欧式看涨期权估值"),
    classroom: ("Five random price paths start at the same point. We line up a ruler at the end to compare where they finish.", "同一支笔从同一点画出五条随机价格路径。我们在最末端对齐尺子，看五个终点能差多远。"),
  ),
  'MATH412': (
    first: ("Check that a shift has no norm on C[0,1]", "验证C[0,1]上移位算子无范数"),
    second: ("Prove the spectrum of a self-adjoint operator is real", "证明自伴算子本征值实"),
    classroom: ("We start with a projection in the plane. When we switch to functions, the same distance calculation still has a job.", "先在普通平面上做投影。换成一组函数时，黑板上算距离的那一步居然还用得上。"),
  ),
  'MATH413': (
    first: ("Find eigenvalues of a diagonal matrix by hand, compare with numpy", "手算两对角矩阵特征值，比对numpy"),
    second: ("Rewrite a loop for matrix multiplication on an FMA", "改写循环计算FMA上的矩阵乘"),
    classroom: ("We solve the same numerical problem with two step sizes. The group that takes longer gets the first error plot on the wall.", "同一个矩阵问题让我们换两种步长算。算得更久的那组先把误差图贴上了墙。"),
  ),
  'MATH414': (
    first: ("Write a constrained QP and its Lagrangian", "写出带约束二次规划，列出拉格朗日函数"),
    second: ("Write an LQR problem with its Riccati equation", "写出LQR问题，给出黎卡提方程"),
    classroom: ("We tune a controller to stop a cart. The error gets smaller, but the cart rocks back and forth before it settles.", "先让大家调一个把小车停稳的控制器。误差是降下来了，小车却来回晃了好几次。"),
  ),
  'MATH450': (
    first: ("Construct a dense set of measure zero", "构造零测度稠密集"),
    second: ("Show a countable union of null sets is null", "验证可数个零测集之并为零"),
    classroom: ("We cover the rationals in an interval with tiny intervals. The board fills up, yet the total length can be made smaller still.", "给区间里的有理数挨个分一小段覆盖。黑板快写满了，总长度还可以压得更小。"),
  ),
  'PE': (
    first: ("Draw the badminton court lines and mark the singles sidelines", "画出羽毛球场线并标出单打边线"),
    second: ("Rally twenty clear shots and note each miss", "连续高远球打二十拍并记录失误"),
    classroom: ("We pair up for serves. One serves and the other watches where the shuttle lands. After swapping, I finally see which side I keep missing.", "发球时让我们两人一组。一人发，一人专看落点。换手以后我才知道自己的球总往哪边跑。"),
  ),
  'PHYS121': (
    first: ("Hang weights on a cart, measure acceleration, and check F=ma", "在小车上挂砝码测加速度，验证 F=ma"),
    second: ("Sketch a projectile's trajectory and label its velocity components at the peak", "画出斜抛运动轨迹，标出最高点的速度分量"),
    classroom: ("Analyzing projectile motion, the professor drew the velocity arrow beside the path split into horizontal and vertical parts, noting that at the peak the vertical part is zero while the horizontal part stays constant.", "分析斜抛运动时，教授把速度箭头拆成水平和竖直两段画在旁边，说明竖直分量在最高点为零，而水平分量不变。"),
  ),
  'PROJECT': (
    first: ("List three tasks to finish this week", "列出本周要完成的三项任务"),
    second: ("Give a partner one specific comment on their plan", "给同伴的方案写一条具体反馈"),
    classroom: ("Each team shows the part that still won’t run. When our turn comes, someone in the back has hit the same snag.", "每组把还没跑通的那一步投出来。轮到我们时，后排刚好有人踩过同一个坑。"),
  ),
  'SOSC101': (
    first: ("Write down one falsifiable hypothesis.", "写下一个可证伪的假设"),
    second: ("List three perspectives on one subject.", "列出研究对象的三种视角"),
    classroom: ("Two groups word the same survey question differently. When the answers come back, the comparison gets the room talking.", "同一个调查问题让两组换了个问法。收回来的答案摆在一起，教室里立刻有了话聊。"),
  ),
  'STAT101': (
    first: ("Compute the mean and SD of one small sample.", "计算样本均值与标准差"),
    second: ("Draw a boxplot for the same data.", "给同一组数据画箱线图"),
    classroom: ("We split survey results by class. A difference that looked obvious in the pooled data needs a new explanation.", "把一张调查表按班级拆开再算。合起来时看着明显的差别，分组以后就得重新解释。"),
  ),
  'STAT102': (
    first: ("Compute the mean and median of a dataset and explain when they diverge", "计算一组数据的均值与中位数，并说明何时两者相差较大"),
    second: ("Plot a histogram and decide whether the distribution is right- or left-skewed", "绘制直方图，判断数据分布是右偏还是左偏"),
    classroom: ("We add a high earner to a wage dataset. The mean jumps while the median sits still.", "把一位高收入者添进同一组工资数据。均值跟着跳，中位数还稳稳待在原处。"),
  ),
  'STAT301': (
    first: ("Compute a two-sample t-test by hand", "手算两样本t检验"),
    second: ("Explain why p is not P(H0 true)", "解释p值并非零假设为真"),
    classroom: ("We assume the groups do not differ, shuffle the labels and recalculate. A reference distribution builds up on screen.", "让大家先假设两组没差别，再打乱标签重算。屏幕上慢慢堆起一张可以对照的分布图。"),
  ),
  'SW1': (
    first: ("Write a one-page problem statement for your project.", "写一页项目问题陈述"),
    second: ("List the first three milestones your project will hit.", "列出项目最先到期的三个里程碑"),
    classroom: ("My first project pitch gets two questions. What do I want to find out, and who will I talk to first? I leave with an interview to arrange.", "第一次带选题去，只被问了两件事：想弄清什么，打算先找谁聊。回来我就约到了第一次访谈。"),
  ),
  'SW2': (
    first: ("Write three short notes on each piece in the portfolio.", "给每件作品写三段评注"),
    second: ("Update the work list and mark what changed.", "更新作品清单并划出改动"),
    classroom: ("I bring my first draft and the current one. The figure that changed most turns out to be a good way to explain the project.", "请我把第一稿和现在这稿一起带去。原来改得最多的那张图，正好能讲清整个项目。"),
  ),
  'WOC': (
    first: ("Split one long sentence and read it aloud", "把长句拆成两句再读一遍"),
    second: ("Restate a partner's point in one minute", "用一分钟复述同伴的观点"),
    classroom: ("After a one-minute talk, listeners repeat one thing they remember. Their choice is a fair way from the point I thought I’d made.", "读完一分钟发言稿，让听的人只复述一句。大家记住的话和我最想讲的那句差得挺远。"),
  ),
  'WOC201': (
    first: ("Cite two sources with page numbers", "引用两篇来源，标页码"),
    second: ("Split one long sentence into two readable ones", "把一段长句拆成两句可读句"),
    classroom: ("Partners get short essays with opposing views. Only after reading do we realize both authors cite the same survey.", "把两篇立场相反的短文分给同桌。我们读完才发现，两边引用的竟然是同一项调查。"),
  ),
  'WOC202': (
    first: ("Address two reviewer comments in a response letter", "针对评审意见做两点回复信"),
    second: ("Merge three paragraphs into one tighter argument", "合并三段论据，中心论更清楚"),
    classroom: ("We put two openings from the same paper side by side. The first promises a whole city. The second names the street it will actually study.", "把同一篇论文改过的两个开头贴在一起。第一版谈整座城市，第二版终于说清要研究哪条街。"),
  ),
  'WOC211': (
    first: ("Write one sentence stating a testable research gap", "补写一句可检验的研究缺口"),
    second: ("Rewrite your research question using two papers", "用两篇文献改写研究问题"),
    classroom: ("After a proposal pitch the first question is, “If you started tomorrow, where would you look for your first piece of evidence?”", "听完选题先问一句：「假如明天就开工，你打算去哪儿找第一条证据？」"),
  ),
  'WRIT': (
    first: ("Find the main claim in a partner’s draft and flag one passage that needs evidence.", "读同桌的初稿，找出中心论点，标出一处还需要证据的地方。"),
    second: ("Revise the opening paragraph so the reader knows which question the essay answers.", "修改文章的第一段，让读者看出你要回答哪个问题。"),
    classroom: ("My partner reads my opening about my grandmother and keeps asking about her kitchen radio. That radio opens my second draft.", "让同桌读我的开头。我本来想写外婆，她读完却一直在问厨房里那台收音机。第二稿我就从收音机写起。"),
  ),
};

CampusCopy campusAssignment(String course, int round) {
  final work = campusCoursework[course];
  if (work == null) return ('Revisit a class example', '重做一道课堂例题');
  return round.isOdd ? work.first : work.second;
}

CampusTask campusClassTask(String course) => CampusTask(
    'classroom:$course', ('Attend $course', '上 $course'),
    campusCoursework[course]?.classroom ?? ('Attend class', '去上课'),
    'academic', 0, 0, course: course);
