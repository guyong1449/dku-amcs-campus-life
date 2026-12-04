import '../domain/engine/ending_engine.dart';

const classroomLines = {
  1: ("The email that said “next week” just vanished. Someone in the class chat has a screenshot.", "老师撤回了那封写着「下周交」的邮件。课群里已经有人翻出截屏。"),
  2: ("Two messages arrive together. “Waiting for your code.” “I’m waiting for your data.”", "群里两条消息挨在一起。「等你推代码。」「我在等你的数据。」"),
  3: ("The fan and the desk lamp cut out together. In the dark someone asks, “Did anyone save?”", "风扇和台灯一起停了。黑暗里有人小声问了一句：「你们刚才保存了吗？」"),
  4: ("The table next to us got the new dish. We follow the smell to the counter, then the line back to its end.", "隔壁桌端回一份新菜。我们循着香味找到窗口，也找到了队尾。"),
  5: ("My roommate has turned out the light. My cursor is still blinking at the start of paragraph three.", "室友已经关灯。我的光标还停在第三段开头。"),
  6: ("The class moves on my calendar. The group that finally found a meeting time yesterday starts another poll.", "日历弹出调课通知。昨天刚凑齐人的小组立刻又开了个时间投票。"),
  7: ("I open my notes. The bookmark in the last chapter still says “next week.”", "我翻开笔记。夹在最后一章的书签上还写着「下周再看」。"),
  8: ("After the talk a few students stay to ask about courses. A friend saves me a spot.", "宣讲结束后还有人围着学长问课。朋友给我占了个位置。"),
  9: ("The scholarship email is out. Across the table another student is refreshing their inbox.", "奖学金通知刚发到邮箱。坐我对面的同学也在刷新。"),
  10: ("The alarm rings twice. I reach for the water by my bed and pull the blanket back up.", "闹钟响了两遍。我伸手摸到床边那杯水，又把被子拉了回来。"),
  11: ("My roommate peers over the edge of the bunk. “One spot left. You in?”", "隔壁床探出半个脑袋：「缺一个。你这一局来不来？」"),
  12: ("My timetable reloads. A square that had a course in it a second ago is blank.", "课表重新载入。刚才还有字的那一栏空了。"),
  13: ("A window seat opens in the library. An outlet, a lamp and a whole desk to myself.", "图书馆窗边空了个座。插座、台灯和桌面全是我的了。"),
  14: ("Midterm results are up. We open the same page and go quiet for a moment.", "期中成绩出来了。大家点开同一页，各自安静了一会儿。"),
  15: ("A senior unfolds an old timetable. The paper is fraying, but the pencil marks are still there.", "学长翻到自己当年的课表。纸都起毛了，那几处铅笔记号还在。"),
};

const eventChoices = {
  4: ('去食堂', '继续学习'),
  5: ('通宵赶工', '先去睡觉'),
  8: ('留在 AMCS', '转专业'),
  11: ('加入开黑', '谢绝邀请'),
};

const eventNotes = {
  1: '优先级反转发生于高优先级任务依赖低优先级任务时。游戏用突然插入的 DDL 表现代办顺序被打乱的压力。',
  2: '死锁可能在多个进程各持有资源又互相等待时发生。队友相互等待提交，是这个依赖环的课堂类比。',
  3: '掉电会让未写入持久存储的数据丢失。App 使用后台存储 Isolate 完成原子写入，并保留上个有效快照。',
  4: '等待 I/O 的进程处于阻塞状态。排食堂队伍占用你的时间，期间课程队列无法获得这个时间片。',
  5: '内存泄漏是程序长期保留已经用不到的内存。游戏借用这个概念表现短期赶工耗尽可恢复的资源。',
  6: '设备可以发出中断，触发处理、推迟或恢复任务。课程时间片的前后移位对应延迟处理。',
  7: '访问不在当前物理内存中的有效页可能触发缺页处理。发现没有准备过考点，需要回去加载笔记。',
  8: 'fork 创建新的进程，父子进程随后可以走不同的控制流。专业分流借用了这种分支的直觉。',
  9: '吞吐量是单位时间内完成的任务数。成绩奖励体现了在有限学期时间内完成工作的结果。',
  10: '故障注入用可控故障检验系统在资源下降时的行为。发烧减少本回合仍能使用的时间片。',
  11: '并发任务竞争同一资源会产生等待或需要仲裁。游戏里竞争的是当晚的 AP 和睡眠预算。',
  12: '进程终止会将任务从调度队列移除。退掉一门选修也会取消它尚未执行的时间片。',
  13: '缓存命中让请求直接得到常用数据，减少访问开销。找到图书馆座位后，每格 AP 可以推进更多进度。',
  14: '反馈回路会把观测结果送回控制决策。期中进度检查让你能在学期末前调整策略。',
  15: '持久化保存的数据可以跨越一次运行。下一局仍可在记忆库查到已记录的攻略。',
};

const endingText = {
  EndingType.kernelPanic: ('Kernel Panic · 内核恐慌', '理智归零。本局结束，记忆库已将本次结局保存。'),
  EndingType.runaway: ('转专业跑路', '这条学业路径结束了。新的进程可以在另一条路上开始。'),
  EndingType.perfectGpa: ('满绩传说', '累计 GPA 达到 3.8。就绪队列按时清空。'),
  EndingType.happyFish: ('快乐摸鱼', '保持了充足睡眠，也把每门课都学到了及格。'),
  EndingType.canteenKing: ('食堂常客', '四年毕业。在学习队列以外，你也给校园生活留了时间片。'),
  EndingType.hiddenScheduler: ('重生之我在 DKU 当调度器', '你实现了第二次毕业，并集齐全部 15 种校园事件。'),
  EndingType.normalGraduation: ('普通毕业', '八学期进程已结束，课表和成绩已留在本局档案。'),
};

const bonusText = {
  'starter': ('开学礼包', '满睡眠开始，额外 10 点储备抵扣下一次睡眠损耗。'),
  'course': ('隐藏课程', '下一局的选修池增加 OS 000「调度器生存指南」。'),
  'guide': ('攻略提示', '下一局开局显示期中门槛提示。'),
};

const faq = {
  '如何开始？': '在首页选择开始新一局，设置难度和目标 GPA，然后确认学期课表。',
  '一局有多长？': '标准流程为八学期、每学期四回合。大一下后选择 CS 或 MATH Track。',
  '能跳过手动回合吗？': '完成学期注册后，调度页的「快进本学期」会用当前策略和事件默认选项结算剩余回合。',
  '进度保存在哪里？': '保存在本设备的应用私有目录。回合、事件、学期和档案操作完成后会自动保存。',
  '怎样开一局新的？': '在首页选择开始新一局并确认替换当前进度。图鉴、记忆点和个人档案会保留。',
  '四种策略有什么区别？': '打开档案的 OS 知识库，也可在 Scheduler Lab 切换策略，观察同一课表的时间片如何变化。',
  '模拟课表能用来规划现实选课吗？':
      '游戏参考 DKU AMCS 的方向和课号。学期顺序、PE、学分预算和评分均为模拟规则。现实选课请以当届 Bulletin 和选课系统为准。',
};
