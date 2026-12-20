# k-db-surreal

K0651 · 多模型数据库 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

SurrealDB 多租户命名空间/数据库表查询器，要求先选定有效 ns 与 db，再按表号与分页上限检索记录。

## 架构与安装

根门面 [`db_surreal.k`](db_surreal.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import db_surreal;`：

```sh
k add kense-labs/k-db-surreal --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](db_surreal.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：ns 0..2、db 0..2、table_id 0..2 与 limit 0..2 共 36 组多租户查询。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
