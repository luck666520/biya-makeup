# 彼雅妆造 开发说明

项目：彼雅妆造——长沙角色向妆造预约平台
仓库：https://gitee.com/luck666520/biya-makeup （GitHub 同步：https://github.com/luck666520/biya-makeup）
成员：软件技术 2501 班 第 33 组 杨碧英（学号 255102030127，单人组，负责需求、数据库、后端与前台全部模块）

## 一、技术栈（不用任何框架）

| 层次 | 用了什么 | 说明 |
|---|---|---|
| 视图 | JSP 3.1 + JSTL 3.0 | 服务端渲染，`c:forEach` 直接在页面出数据 |
| 控制 | Servlet 6.0（`@WebServlet`） | 一个 Servlet 管一类接口，按「请求方法 + 路径段」分发 |
| 业务 | 普通 Java 类 + `ServiceFactory` | 自己 new 单例，没有 Spring 容器 |
| 数据 | JDBC + 手写 SQL（`mysql-connector-j` 8.3） | 没有 MyBatis，SQL 全在 `dao` 包里 |
| 连接池 | 自写 `core/Db` | `ArrayBlockingQueue` 存连接，ThreadLocal 存事务连接 |
| JSON | 自写 `core/Json` | 序列化 / 解析 / 请求体填实体三合一 |
| 容器 | 外部 Tomcat 10.1.19 | war 包部署，上下文路径 `/` |

依赖只有四个：`jakarta.servlet-api`、`jakarta.servlet.jsp-api`（都是 provided，运行时由 Tomcat 提供）、JSTL 3.0（规范标签库）、MySQL 驱动。

## 二、目录

```
D:\yb\
├── README.md                        本文件
├── .gitignore                       忽略构建产物、IDE 配置与上传图片
├── db\schema.sql                    建库脚本（13 张表、16 条外键、初始数据）
├── yb-server\
│   ├── pom.xml                      war 打包，零框架依赖
│   └── src\main\
│       ├── java\com\yb\
│       │   ├── core\                Config（读配置）、Db（连接池+事务）、Json（JSON 工具）、BaseServlet（接口基类）
│       │   ├── controller\          9 个接口 Servlet + 5 个页面 Servlet
│       │   ├── service\             7 个业务接口 + impl 实现 + ServiceFactory
│       │   ├── dao\                 BaseDao（通用 JDBC）+ 11 个表 DAO
│       │   ├── entity\              11 个实体，和表字段一一对应
│       │   ├── dto\ vo\             入参与出参
│       │   ├── filter\              EncodingFilter、CorsFilter、AuthFilter
│       │   ├── listener\            OnlineSessionListener（在线会话）、DbInitListener（连接池启停）
│       │   ├── util\                TokenUtil（签发校验 token）、PasswordUtil（PBKDF2 加盐）
│       │   └── common\              R 统一返回、BizException、UserContext
│       ├── resources\
│       │   ├── yb.properties        token 密钥、有效期、上传目录
│       │   ├── db.properties        数据库地址与账号（本机开发用）
│       │   └── db.properties.example 配置模板
│       └── webapp\                  14 个 JSP + css/js/img + WEB-INF\web.xml
├── uploads\                         上传图片目录（不进仓库）
└── docs\                            需求、计划书、数据库文档与截图（不进仓库）
```

## 三、环境

| 组件 | 版本 |
|---|---|
| JDK | 17（`D:\JAVAWeb`） |
| Maven | 3.9.12 |
| MySQL | 9.6，库名 `yb_makeup` |
| Tomcat | 10.1.19（Servlet 6 规范，必须是 10.x，9.x 不行） |

## 四、第一次运行

1. 建库（只需一次，脚本会先删库再建，别在有数据的库上跑）

```
cd D:\yb
mysql -u root -p < db\schema.sql
```

脚本会一并灌入基础数据：5 个账号、6 个服装分类、5 个妆面分类、6 件服装、5 套妆面、2 份角色档案、10 条字典项，所以建完库打开首页就有内容。订单、心愿、定制单属于业务流水，不随脚本导入，演示时现场下单即可。

2. 配数据库账号

`yb-server\src\main\resources\db.properties` 里写库地址、账号、密码、连接池大小；`yb.properties` 里写 token 密钥和上传目录。换电脑时照 `db.properties.example` 改一份即可。

3. 打包

```
cd D:\yb\yb-server
mvn clean package -DskipTests
```

产出 `target\yb-server-1.0.0.war`（约 10MB）。

4. 部署到 Tomcat

把 war 复制成 `webapps\ROOT.war`（上下文路径就是 `/`），启动 Tomcat，访问 `http://localhost:8080/api/health`，看到 `"code":0` 就对。

IDEA 里的配置：

1. Maven 面板 `Reload All Maven Projects`；
2. `Project Structure → Artifacts` 里出现 `yb-server:war`；
3. Tomcat 运行配置的「部署」页 `+ → Artifact` 选 `yb-server:war`，**Application context 填 `/`**；
4. 「服务器」页 HTTP 端口 8080。

Application context 必须是 `/`：前端所有接口地址都是 `/api/...` 这种绝对路径，多一层前缀就全 404。

5. 默认账号

建库脚本预置 5 个账号，口令都是 `123456`，库里存的是 PBKDF2 加盐摘要。

| 账号 | 角色 | 能进哪些页面 |
|---|---|---|
| admin | 店主（role 3） | 全部，含订单管理、商品维护 |
| owner | 店主（role 3） | 全部 |
| xiaomei / xiaoya / yang | 顾客（role 1） | 首页、服装、妆面、预约、我的订单、定制单、心愿墙、角色档案 |

## 五、一次请求怎么走

以「查上架服装」为例：

```
浏览器 GET /api/clothes/online?categoryId=1
  → EncodingFilter      设 UTF-8、按需建会话、慢请求打日志
  → CorsFilter          加跨域响应头
  → AuthFilter          GET /api/clothes/** 免登录放行；其它接口校验 token，失败返回 401
  → ClothesApiServlet   BaseServlet.segments() 把路径切成 [api, clothes, online]，按方法+段数分发
  → ClothesServiceImpl  业务规则：只查 is_online=1
  → ClothesDao          JDBC 拼 SQL，BaseDao 负责设参数、映射结果集
  → core/Db             从连接池借一条连接，用完归还
  → BaseServlet.execute 包成 R.ok(data)，Json.write 写成 JSON 回给浏览器
```

页面请求走另一条：

```
浏览器 GET /clothes
  → ClothesServlet.doGet()     查数据
  → request.setAttribute(...)  放进 request 域
  → forward 到 clothes.jsp
  → JSTL 在服务端拼 HTML
```

## 六、关键实现说明

**1. Servlet 怎么接请求**

每个接口类继承 `BaseServlet`，用 `@WebServlet("/api/clothes/*")` 注册通配路径。`service()` 里先 `segments(req)` 拿到路径段，再用 `req.getMethod()` 判断动作：

```java
if (seg.size() == 3) {
    switch (seg.get(2)) {
        case "list"   -> execute(resp, () -> clothesService.listForAdmin(paramLong(req, "categoryId")));
        case "online" -> execute(resp, () -> clothesService.listOnline(paramLong(req, "categoryId")));
        default       -> { /* 当作 /{id} 处理 */ }
    }
}
```

`execute()` 统一做三件事：调业务、把返回值包成 `R.ok(data)`、把异常转成 `R.fail(msg)`。所以每个业务方法里只管抛 `BizException("提示语")`，不用写 try/catch。

**2. JDBC 怎么写**

`BaseDao` 提供 `queryList / queryOne / queryLong / update / insert` 五个方法，参数用可变参数顺序绑定，结果集按「列名转驼峰」反射塞进实体：

```java
public Clothes findById(Long id) {
    return queryOne("SELECT " + COLUMNS + " FROM clothes WHERE id = ? AND is_deleted = 0", Clothes.class, id);
}
```

`insert()` 用 `Statement.RETURN_GENERATED_KEYS` 取回自增主键，插入后实体里就有 id 了。防 SQL 注入靠 `PreparedStatement` 的 `?` 占位，没有一处字符串拼参数。

**3. 事务怎么控**

跨表写（下单要同时写 `order_info` 和 `order_clothes`）用 `core/Db` 自己开事务：

```java
Db.begin();
try {
    orderDao.insert(order);
    for (Clothes c : clothesList) {
        orderClothesDao.insert(order.getId(), c.getId());
    }
    Db.commit();
} catch (RuntimeException e) {
    Db.rollback();
    throw e;
}
```

原理：`Db.begin()` 从池里取一条连接、关掉自动提交，存进 `ThreadLocal`；这期间同一线程里所有 DAO 的 `Db.get()` 返回的都是这条连接；`commit/rollback` 之后把连接还回池子。这就是原来 `@Transactional` 干的事。

**4. 登录态怎么传**

`TokenUtil` 用 JDK 自带的 HMAC-SHA256 签一个 `base64url(userId:role:expireAt).base64url(签名)` 的字符串。`AuthFilter` 从 `Authorization: Bearer xxx` 里取出来验签，通过后把 userId、role 写进 `UserContext`（ThreadLocal），业务层用 `UserContext.requireUserId()` 取，请求结束在 `finally` 里清掉。

**5. 鉴权与放行清单**

免登录：`/api/health`、`POST /api/user/login`、`POST /api/user/register`、`GET /api/clothes/**`、`GET /api/makeup/**`、`GET /api/wish/wall`。其余接口没带有效 token 一律 HTTP 401 + `{"code":401,"msg":"登录已失效，请重新登录"}`。

角色：`role` 1 顾客、2 化妆师、3 店主。商品增删改、上下架、订单审核只给 2/3，顾客调会返回「这个操作只有店员能做」。

**6. 出错时给什么页**

`web.xml` 里注册了三条 `error-page`：404、500、以及 `java.lang.Throwable`，都指向 `webapp/error.jsp`。页面读到 `jakarta.servlet.error.status_code` 决定显示「这个页面不在了」还是「店里出了点状况」，并把出错的地址一起打出来，配了回首页 / 返回上一页 / 看看服装三个出口。

三类响应刻意分开，互不干扰：

| 场景 | 谁处理 | 返回什么 |
|---|---|---|
| 页面地址写错 | 容器 → `error.jsp` | 404 + 品牌错误页 |
| 接口地址写错或参数不对 | Servlet 自己 `writeJson(404, R.fail(...))` | 404 + JSON |
| 图片读不到 | `UploadFileServlet.notFound()` | 404 + `text/plain`，不触发错误页 |

图片那条尤其要注意：如果图片 404 也走 `sendError`，浏览器会拿到一整页 HTML 却按图片去解码，控制台会刷一堆报错。

## 七、接口清单

用户：

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | /api/user/register | 注册，必填账号、密码、手机号；role 可选 1/2 |
| POST | /api/user/login | 登录，返回 token |
| GET | /api/user/me | 带 token 查当前登录人 |

预约订单：

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | /api/order | 顾客下单 |
| GET | /api/order/my?status= | 我的订单 |
| GET | /api/order/{id} | 订单详情，本人或店员可看 |
| PUT | /api/order/{id}/cancel | 顾客取消 |
| GET | /api/order/list?status= | 店员：全部订单 |
| PUT | /api/order/{id}/confirm | 店员：确认接单 |
| PUT | /api/order/{id}/reject?reason= | 店员：驳回，理由必填 |
| PUT | /api/order/{id}/finish | 店员：标记完成 |
| GET | /api/order/slots?date=2026-12-20 | 查当天档期占用 |

服装 / 妆面（把 `/api/clothes` 换成 `/api/makeup` 规则一致）：

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | /api/clothes/list?categoryId= | 后台：全部（含下架） |
| GET | /api/clothes/online?categoryId= | 顾客端：只看上架 |
| POST / PUT / DELETE | /api/clothes、/api/clothes/{id} | 增改删 |
| PUT | /api/clothes/{id}/online?isOnline=0/1 | 上下架 |
| PUT | /api/clothes/{id}/status?status=0/1/2 | 空闲 / 清洗中 / 维修中 |
| GET | /api/clothes/category/list | 分类列表 |
| POST / PUT / DELETE | /api/clothes/category、/api/clothes/category/{id} | 分类增改删 |

档案、定制、心愿、上传：

| 方法 | 路径 | 说明 |
|---|---|---|
| GET / POST / PUT / DELETE | /api/avatar/list、/api/avatar、/api/avatar/{id} | 角色档案 CRUD |
| GET | /api/custom/list?status=、/api/custom/all?status=、/api/custom/{id} | 定制单查询 |
| POST | /api/custom | 顾客提交需求 |
| PUT | /api/custom/{id}/accept、/quote、/finish、/cancel | 受理、报价、完成、取消 |
| GET / POST | /api/custom/{id}/messages | 留言 |
| GET | /api/wish/wall?type=、/api/wish/mine、/api/wish/all?status= | 心愿查询 |
| POST / PUT / DELETE | /api/wish、/api/wish/{id}/reply、/api/wish/{id} | 提交、回应、撤回 |
| POST | /api/upload | 上传图片，字段 `file`，收 jpg/png/webp，≤5MB |
| GET | /upload/202612/xxx.jpg | 读取上传的图片 |
| GET | /api/health | 连通性检查，返回在线会话数 |

## 八、页面

`/` 首页，`/booking.jsp` 预约下单，`/clothes-list.jsp` 全部服装与套餐，`/custom.jsp` 定制需求单，`/wish.jsp` 心愿墙，`/about.jsp` 店铺介绍，`/avatar.jsp` 角色档案，`/login.jsp` 登录注册，`/my.jsp` 我的订单，`/admin.jsp` 订单管理，`/goods.jsp` 商品维护，`/dev.jsp` 接口调试导航。另有服务端渲染的 `/clothes`、`/makeup` 两个入口，分别转发到 `clothes.jsp`、`makeup.jsp`。

全站共用 `/css/brand.css` 与 `/js/account.js`（账号菜单、token 读写）。

## 九、已经实现的业务规则

1. 同一用户下角色名不能重复。
2. 自行测量的档案，身高、胸围、腰围至少填一项。
3. 修改档案时不允许改归属用户。
4. 档案还有未完成订单时不能删，提示先解绑。
5. 服装没有封面图不能上架；套餐没定价不能上架。
6. 同一分类下服装、套餐都不能重名。
7. 分类下还有商品时不能删分类。
8. 被未完成订单占着的服装，不能标成清洗中或维修中，也不能删除。
9. 账号、手机号都不能重复；注册只能选顾客或化妆师。
10. 登录失败统一提示「账号或密码不对」。
11. 预约日期不能选今天以前；下单至少要选一件服装或一个妆面。
12. 只有上架、状态空闲的服装才能被预约；妆面必须上架且已定价。
13. 同一件服装在同一天同一时段只能被一张未结束的订单占用。
14. 顾客只能看到并取消自己的订单；过了预约日期取消需联系店家。
15. 状态流转：待审核→已确认/已驳回，已确认→已完成，待审核或已确认→已取消。

## 十、代码分层约定

```
controller  只收参数、调 service、交给 BaseServlet 包成 R
service     业务规则都写在这里，跨表写操作用 Db 开事务
dao         只有 SQL 与结果集映射，不写业务判断
entity      和表一一对应，手写 getter/setter
dto / vo    接口的入参与出参
core        Config / Db / Json / BaseServlet 四个基础件
filter      EncodingFilter（编码）→ CorsFilter（跨域）→ AuthFilter（登录校验）
listener    DbInitListener（连接池启停）、OnlineSessionListener（在线会话数）
common      R 统一返回、BizException、UserContext
```

新增功能按这个顺序加：表 → entity → dao（写 SQL）→ service（写规则）→ servlet（写路由）→ JSP。不要跨层写代码。
