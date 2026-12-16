# 彼雅妆造 开发说明

项目：彼雅妆造——长沙角色向妆造预约平台
仓库：https://github.com/luck666520/biya-makeup
成员：软件技术 2501 班 第 33 组 杨碧英（学号 255102030127，单人组，负责需求、数据库、后端与前台全部模块）

## 一、目录

```
D:\yb\
├── README.md                        本文件
├── .gitignore                       忽略构建产物、IDE 配置、本地密码配置与上传图片
├── db\schema.sql                    建库脚本（含建表与初始数据）
├── yb-server\                       SpringBoot 后端 + 前台页面
│   ├── pom.xml                     依赖与版本锁
│   └── src\main\
│       ├── java\com\yb\             controller（含 5 个 Servlet）/ service / dao / entity / util / filter / listener / dto / vo / common / config
│       ├── resources\
│       │   ├── application.yml      本地配置（含数据库密码，不进仓库）
│       │   ├── application.yml.example  配置模板，新环境照此复制
│       │   └── static\              css、js、img 静态资源
│       └── webapp\                  14 个 JSP 页面 + WEB-INF\web.xml
├── uploads\                         商品图片上传目录（不进仓库）
└── docs\                            需求、计划书、数据库文档与截图（不进仓库）
```

## 二、环境

| 组件 | 版本 | 状态 |
|---|---|---|
| JDK | 17 | 已装 |
| Maven | 3.9.12 | 已装 |
| Node | 22 | 已装 |
| MySQL | 9.6 | 已装，库名 yb_makeup |

## 三、第一次运行

1. 建库（只需一次，脚本会先删库再建，注意别在有数据的库上跑）

```
cd D:\yb
mysql -u root -p < db\schema.sql
```

2. 配数据库密码

仓库里不带密码。把 `yb-server\src\main\resources\application.yml.example` 复制一份、改名为 `application.yml`，再把 `password` 改成你的 MySQL 密码（顺带把 `yb.token.secret` 换成一串随机字符）。

`application.yml` 已在 `.gitignore` 里，属于本地配置，改动不会被提交，也不会把密码推到远端。

3. 启动后端

```
cd D:\yb\yb-server
mvn spring-boot:run
```

控制台出现「彼雅妆造后端已启动：http://localhost:8081」就成功了。

4. 验证（内嵌运行）

浏览器打开 `http://localhost:8081/api/health`，能看到 `"code":0` 就对。

5. 用外部 Tomcat 10.1 跑（清单要求的那条路）

工程已改成 war 打包：`packaging` 是 `war`，`spring-boot-starter-tomcat` 转为 `provided`，启动类 `YbApplication` 继承 `SpringBootServletInitializer`。所以内嵌运行和丢进 Tomcat 两种方式都能用，代码只有一份。

IDEA 里的配置顺序：

1. Maven 面板点 `Reload All Maven Projects`，让 IDEA 认出 war 打包；
2. `Project Structure → Artifacts` 里出现 `yb-server:war exploded`（没出现就手动 `+ → Web Application: Exploded → From Modules`，模块选 yb-server）；
3. `Run/Debug Configurations` 里那个 Tomcat 10.1.19 配置，到「部署」页 `+ → Artifact` 选 `yb-server:war exploded`，**Application context 填 `/`**；
4. 「服务器」页 HTTP 端口 8080，`On 'Update' action` 选 `Update classes and resources`。

Application context 必须填 `/` 的原因：war 默认上下文路径是项目名（`/yb-server`），而前端 11 个页面里 58 处接口地址都是 `/api/...` 绝对路径，一旦多出 `/yb-server` 前缀就全部 404。填 `/` 后打开 `http://localhost:8080/index.jsp`，表现和内嵌运行完全一致。

`AuthInterceptor` 已经按 `contextPath` 剥离后再比对放行清单，所以即使上下文不是 `/`，健康检查、登录、注册也不会被误拦。

命令行方式（不依赖 IDEA）：

```
cd D:\yb\yb-server
mvn package -DskipTests
```

产出 `target\yb-server-1.0.0.war`（约 33.5MB），复制成 Tomcat 的 `webapps\ROOT.war`，启动 Tomcat 后访问 `http://localhost:8080/api/health`。

6. 默认账号

建库脚本里预置了 5 个账号，初始口令都是 `123456`。库里存的是 PBKDF2 加盐摘要，登录页输入明文即可。

| 账号 | 角色 | 能进哪些页面 |
|---|---|---|
| admin | 店主（role 3） | 全部，含订单管理、商品维护 |
| owner | 店主（role 3） | 全部，含订单管理、商品维护 |
| xiaomei | 顾客（role 1） | 首页、服装、妆面、预约、我的订单、定制单、心愿墙、角色档案 |
| xiaoya | 顾客（role 1） | 同上 |
| yang | 顾客（role 1） | 同上 |

第一次登录后用右上角账号菜单可以切换账号或退出登录。

## 四、当前接口

用户与登录：

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | /api/user/register | 注册，必填：账号、密码、手机号；role 可选 1 顾客 / 2 化妆师 |
| POST | /api/user/login | 登录，必填：账号、密码，返回 token |
| GET | /api/user/me | 带 token 查当前登录人 |

请求体示例：

```json
{ "username": "xiaoya", "password": "123456", "phone": "13800138000", "role": 1 }
```

**鉴权规则**：除 `/api/health`、`/api/user/login`、`/api/user/register`，以及 `GET /api/clothes/**`、`GET /api/makeup/**`（顾客浏览用）以外，所有接口都要在请求头带 `Authorization: Bearer <token>`，否则返回 HTTP 401。token 有效期 7 天，secret 在 `application.yml` 的 `yb.token.secret`，上线前必须换掉。

**角色权限**：`role` 为 1 顾客、2 化妆师、3 店主。服装、妆面、分类的增删改和上下架只有 2 / 3 能调，顾客调会返回「这个操作只有店员能做」。订单的审核类接口同样只开放给店员。

页面：`/` 顾客首页，`/booking.jsp` 预约下单，`/clothes-list.jsp` 全部服装与全部套餐，`/custom.jsp` 定制需求单，`/wish.jsp` 心愿墙，`/about.jsp` 店铺介绍与常见问题，`/avatar.jsp` 角色档案，`/login.jsp` 登录注册，`/my.jsp` 我的订单，`/admin.jsp` 订单管理后台，`/goods.jsp` 商品维护（服装与妆面），`/dev.jsp` 接口调试导航。全站共用 `/css/brand.css` 管字体层级、图片淡入、骨架屏、空态、焦点样式这些细节。

**图片上传**：`POST /api/upload`，表单字段 `file`，收 jpg / png / webp，单张不超过 5MB，需登录。文件落在 `yb.upload.dir`（默认 `D:/yb/uploads`）下按月分目录，返回 `{"url":"/upload/202612/xxx.jpg"}`，页面直接把这个地址当图片 src 用。定制单的参考图和心愿墙的配图都走这里。商品维护页新增/编辑商品时，封面图和详情图也是点框选图上传，不用再手填路径；以前填的 `/img/xxx.jpg` 仍然能正常显示。

**账号菜单**：`/js/account.js`，10 个页面统一引入。登录后顶栏用户名旁边会多一个 ▾，点开是「我的订单 / 角色档案 / 定制需求 /（店员）订单管理、商品维护 / 切换账号 / 退出登录」。退出登录清掉 `yb_token` 和 `yb_user` 后回首页，切换账号清掉后回登录页。地址带 `#acct` 时菜单默认展开，方便截图演示。

**顾客端主流程**：首页挑服装或妆面 → 点卡片带参数进 `/booking.jsp?clothesId=1`（或 `?makeupId=1`）→ 选日期时段、勾服装、选妆面、选角色档案、写备注 → 提交 → 跳到「我的订单」等待审核。下单页实时显示金额，计算公式是 **妆面价 + 所选服装的租用价之和**；没标价的服装不计入（按 0 算，到店再谈）。

预约订单：

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | /api/order | 顾客下单，返回完整订单 |
| GET | /api/order/my?status= | 我的订单，可按状态筛 |
| GET | /api/order/{id} | 订单详情，本人或店员可看 |
| PUT | /api/order/{id}/cancel | 顾客取消 |
| GET | /api/order/list?status= | 店员：全部订单 |
| PUT | /api/order/{id}/confirm | 店员：确认接单 |
| PUT | /api/order/{id}/reject?reason= | 店员：驳回，理由必填 |
| PUT | /api/order/{id}/finish | 店员：标记完成 |

下单请求体示例：

```json
{
  "orderDate": "2026-12-20",
  "timeSlot": "09:00-11:00",
  "avatarId": 1,
  "makeupId": 1,
  "clothesIds": [1, 3],
  "remark": "想要淡一点的眼妆"
}
```

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | /api/health | 连通性检查 |
| GET | /api/avatar/list?userId=1 | 某用户的全部角色档案 |
| GET | /api/avatar/{id} | 档案详情 |
| POST | /api/avatar | 新建档案 |
| PUT | /api/avatar | 修改档案 |
| DELETE | /api/avatar/{id} | 删除档案 |

服装：

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | /api/clothes/list?categoryId= | 后台：全部服装（含下架） |
| GET | /api/clothes/online?categoryId= | 顾客端：只看上架的 |
| POST / PUT / DELETE | /api/clothes、/api/clothes/{id} | 增改删 |
| PUT | /api/clothes/{id}/online?isOnline=0/1 | 上下架 |
| PUT | /api/clothes/{id}/status?status=0/1/2 | 空闲/清洗中/维修中 |
| GET | /api/clothes/category/list | 分类列表 |
| POST / PUT / DELETE | /api/clothes/category | 分类增改删 |

妆面套餐：把上面的 `/api/clothes` 换成 `/api/makeup` 即可，规则一致。

目前库里有 6 件服装、5 个妆面，每个分类都至少有一件，全部已上架：

| 分类 | 服装 | 妆面 |
|---|---|---|
| 汉服 / 古风氛围 | 明制交领襦裙（S/M/L） | 唐风复原妆 ¥368 / 90 分钟 |
| 旗袍 / 复古港风 | 墨绿丝绒旗袍（S/M/L） | 港风红唇妆 ¥328 / 90 分钟 |
| 轻婚纱 / 写真精致 | 白纱长裙（S/M） | 写真立体精妆 ¥398 / 100 分钟 |
| 日常写真 / 清透日常 | 法式白衬衫米色半裙（S/M/L） | 清透裸光日常妆 ¥268 / 60 分钟 |
| 港风复古 | 墨红碎花吊带长裙（S/M/L） | — |
| 甜酷辣妹 / 甜酷创意 | 黑针织短上衣配工装裤（S/M） | 亮片甜酷妆 ¥428 / 120 分钟 |

每件商品都配了详情图集（`imgList`），形如 `/img/hanfu1.jpg,/img/hanfu1_d1.jpg`，列表页点卡片进详情可以翻图。图集第一张通常是封面，后面是面料、裙摆、眼妆一类的局部特写。

服装表有 `price` 字段（租用价，一套一档期），和妆面一样是上架前提：没定价的商品点上架会被拦下，提示「还没填租用价，定价之后再上架」。当前定价：明制交领襦裙 ¥168、墨绿丝绒旗袍 ¥198、白纱长裙 ¥268、法式白衬衫米色半裙 ¥128、墨红碎花吊带长裙 ¥158、黑针织短上衣配工装裤 ¥138。

新建服装的请求体示例：

```json
{
  "categoryId": 1,
  "clothesName": "明制交领襦裙",
  "sizeInfo": "S/M/L",
  "styleTag": "古风",
  "coverImg": "/img/hanfu1.jpg",
  "status": 0,
  "isOnline": 0
}
```

新建档案的请求体示例：

```json
{
  "userId": 1,
  "avatarName": "我的角色",
  "styleTag": "国风,写真",
  "measureType": 1,
  "height": 165,
  "bust": 88,
  "waist": 66,
  "hip": 92,
  "remark": "不要红色眼影，对胶水过敏"
}
```

## 五、已经实现的业务规则

1. 同一用户下角色名不能重复。
2. 自行测量的档案，身高、胸围、腰围至少要填一项，否则档案没有参考价值。
3. 修改档案时不允许改归属用户。
4. 删除档案时，如果还有未完成的普通订单或定制订单绑着它，直接拒绝，提示先解绑。
5. 服装没有封面图不能上架；价格没填的套餐也不能上架。
6. 同一分类下服装、套餐都不能重名。
7. 分类下还有服装（套餐）时，不能删分类。
8. 已经被未完成订单订走的服装，不能标成清洗中或维修中，也不能直接删除。
9. 注册时账号 4-20 字符、密码 6-20 字符、手机号 11 位且以 1 开头，三项都必填。
10. 账号、手机号都不能重复；注册只能选顾客或化妆师，店主账号只能后台开。
11. 登录失败统一提示「账号或密码不对」，不区分是账号不存在还是密码错。
12. 预约日期不能选今天以前；下单至少要选一件服装或一个妆面。
13. 只有上架、且状态为空闲的服装才能被预约；妆面必须上架且已定价。
14. 同一件服装在同一天同一时段只能被一张未结束的订单占用（状态 0/1/2），冲突直接拒绝。
15. 顾客只能看到并取消自己的订单；订单过期后取消需联系店家。
16. 状态流转：待审核→已确认/已驳回，已确认→已完成，待审核或已确认→已取消。

## 六、下一步

1. ~~下单页面（选档期、选服装、选妆面的前端表单）~~ 已完成 `/booking.jsp`
2. ~~订单审核后台~~ 已完成 `/admin.jsp`（店员进，按状态筛选、确认、驳回、完成）
3. ~~角色档案管理页~~ 已完成 `/avatar.jsp`（新建、修改、删除，围度与测量方式）
4. ~~服装与妆面的后台维护页~~ 已完成 `/goods.jsp`（上下架、改价、改状态、分类管理）
5. ~~档期可视化管理~~ 已完成 `/booking.jsp` 内置（选日期即调 `/api/order/slots`，被占时段挂单数，被占的服装与妆面自动置灰并标「这个时段已约」）
6. ~~全部服装与全部套餐的独立列表页~~ 已完成 `/clothes-list.jsp`（`?kind=makeup` 切妆面，分类筛选、清洗维修置灰、按名称或风格搜索、`?id=3` 直开详情、`?q=港风` 带搜索词进入、详情页可翻图集）
7. ~~定制单与留言~~ 已完成 `/custom.jsp`（顾客提交需求、双向留言、取消；店员受理、给方案报价、标记完成）
8. ~~心愿反馈~~ 已完成 `/wish.jsp`（免登录可看墙，登录可写，店员可回应，本人未回应前可撤回，支持配图）
9. ~~页脚三个占位链接~~ 已完成 `/about.jsp`（店铺介绍、常见问题、联系我们）
10. ~~定制单与心愿的图片上传~~ 已完成 `POST /api/upload`
11. 小程序阶段接微信登录（openid 字段已预留）

## 七、代码分层约定

```
controller  只收参数、调 service、返回 R
service     业务规则都写在这里，controller 不做判断
dao         只做数据库操作，不写业务逻辑（MyBatis-Plus 的 Mapper 接口都放在这个包）
entity      和表一一对应
dto / vo    接口的入参与出参，和表结构解耦
util        与业务无关的通用工具：TokenUtil 签发校验、PasswordUtil 加盐摘要
filter      过滤器，在 MVC 之前执行：EncodingFilter 统一 UTF-8 并按需建会话
listener    监听器：OnlineSessionListener 统计在线会话数，健康检查接口可查
common      跨层共用的基础件：R 统一返回、BizException、UserContext、全局异常处理
config      配置类：拦截器、过滤器与监听器注册、静态资源映射、跨域
```

一次请求的完整链路：

```
EncodingFilter（编码 + 建会话）
  → AuthInterceptor（校验 token，未登录抛 401）
    → Controller（收参数、校验）
      → Service（业务规则、事务）
        → Dao（SQL）
```

新增功能时按这个顺序加，不要跨层写代码，后面改起来才不疼。

运行中的服务可以直接看到分层是否生效：`GET /api/health` 返回的 `onlineSessions` 就是 `OnlineSessionListener` 维护的值，打开任意一个页面它会 +1。

## 八、JSP + Servlet 的写法

视图层用 JSP，控制器用 Servlet，这是清单要求的另一条主线，和前面的 Spring MVC 接口并存：

```
yb-server/src/main/webapp/          ← JSP 页面都在这里（war 打包时打进去）
├── index.jsp   首页（欢迎页）
├── login.jsp   登录 / 注册（表单提交给 Servlet）
├── clothes.jsp  服装列表（服务端渲染）
├── makeup.jsp   妆面列表（服务端渲染）
├── admin.jsp   后台、goods.jsp 商品、booking.jsp 下单、my.jsp 我的订单……
└── WEB-INF/web.xml
```

Servlet 控制器都在 `com.yb.controller` 包下，用 `@WebServlet` 注册：

| Servlet | 路径 | 干什么 |
|---|---|---|
| `LoginServlet` | `GET/POST /login` | GET 打开登录页；POST 校验账号密码，成功把登录信息写进 session 再跳首页，失败回登录页并带上错误原因 |
| `RegisterServlet` | `POST /register` | 注册，成功直接登录 |
| `LogoutServlet` | `GET /logout` | 清 session |
| `ClothesServlet` | `GET /clothes` | 查上架服装和分类，forward 到 `clothes.jsp` |
| `MakeupServlet` | `GET /makeup` | 查上架妆面，forward 到 `makeup.jsp` |

一次请求的完整链路（以服装列表为例）：

```
浏览器 GET /clothes
  → ClothesServlet.doGet()                  控制器
  → ClothesService.listOnline()             业务层
  → ClothesMapper（MyBatis-Plus）           数据层
  → MySQL 查 clothes 表
  → request.setAttribute("clothesList", …)  数据放进 request 域
  → forward 到 clothes.jsp                  转发
  → <c:forEach> + EL 在服务端拼 HTML        视图渲染
  → 浏览器收到的已经是带数据的 HTML
```

`clothes.jsp` 里没有一条 AJAX，右键查看网页源代码就能看到服装名和价格，这是 JSP 和纯静态页最直观的区别。

几个实现上的注意点：

1. Servlet 不用注入 Spring 的 Bean，`HttpServlet` 里通过 `WebApplicationContextUtils.getWebApplicationContext(servletContext)` 拿到容器再 `getBean`，所以 Service、Mapper 一行都不用重写。
2. JSTL 用的是 3.0 版，taglib 地址是 `jakarta.tags.core`，不是老教程里的 `http://java.sun.com/jsp/jstl/core`。
3. 大部分 JSP 页面头部加了 `isELIgnored="true"`，因为页面里 JS 用了 `${…}` 模板字符串，不关掉 EL 会被当成表达式去解析而报错。`login.jsp`、`clothes.jsp`、`makeup.jsp` 这几页要输出数据，保持 EL 开启。
4. JSP 只有在 外部 Tomcat 部署（war）时才生效，直接跑 `main` 方法用内嵌 Tomcat 是打不开 `.jsp` 的，会 404。
5. `web.xml` 里不要写 `<absolute-ordering>`，否则 Tomcat 不再扫描 `SpringBootServletInitializer` 的初始化器，Spring 容器起不来。



