# Python 指南

适用于 Python 实现、重构、代码审查和新建 Python 项目初始化。
优先遵循既有仓库惯例；以下默认规则仅在仓库未另行约定时生效，且绝不扩大授权范围。

## 工具链与基线

- 新项目默认使用 `uv` 并以 `pyproject.toml` 作为统一配置入口（提交 `uv.lock`），使用 `ruff` 做代码检查与格式化、`ty`（或 `mypy`）做静态类型检查、`pytest` 运行测试；在已有仓库中尊重其声明的工具，并通过仓库环境执行命令（如 `uv run`）。
- 语法与标准库选型匹配 `requires-python`（新项目默认 Python 3.13+）：使用内置泛型（`list[str]`、`X | None`、PEP 695 类型参数）、`collections.abc` 抽象接口（`Sequence`、`Mapping`、`Iterable`）、`pathlib.Path` 以及标准库 `tomllib` / `zoneinfo`。

## 建模、类型与约定

- 在边界使用 `Pydantic v2`（热路径吞吐优先时可用 `msgspec`）解析并校验不可信载荷与配置，避免手写 `dict` 拆包或基于反射的参数注入。
- 内部值对象使用 `@dataclass(slots=True, frozen=True)`，封闭领域值域与谓词使用 `StrEnum`/`IntEnum`；将可变运行/业务配置与稳定枚举分离，仅在存在真实多实现边界时引入 `Protocol`。
- 显式标注公共 API 类型，避免泄露 `Any` 或使用可变默认参数；布尔开关或多个同类型参数优先使用仅关键字参数（`*`），当 `0`、`""` 或空集合属于合法值时用 `is None` / `is not None` 替代真值判断。
- 保持 `__init__.py` 轻薄且无副作用；避免通配符导入、导入期 I/O 或强顺序依赖导入链，并在公共包边界显式声明 `__all__`。
- 小规模或封闭集合采用显式接线；对高频变更的扩展点，优先使用装饰器、`__init_subclass__` 或显式模块注册表而非元类，确保注册项可被静态发现，并在启动或测试中校验完整性。

## 运行时、异步与测试

- 内部时间统一使用带时区的 `datetime.now(UTC)`（禁用 `datetime.utcnow()` 与无时区时间），仅在日历切分或展示边界用 `zoneinfo.ZoneInfo` 转换；金额与余额采用整型最小单位，或以 `int`/`str`（禁用 `float`）构造 `Decimal`。
- 捕获具体异常，禁止裸 `except:`；在宽边界捕获 `Exception` 以确保 `asyncio.CancelledError` 与系统信号正常传播，并用 `raise ... from err` 保留异常链。
- 将客户端、连接池与生产者绑定到显式上下文管理器或应用 lifespan 钩子，而非类/模块级可变单例或 ORM 钩子；保持事件循环非阻塞（使用异步驱动或 `asyncio.to_thread`），优先使用 `asyncio.TaskGroup` 而非无追踪后台任务。
- 使用 `pytest` 编写简洁测试，通过窄作用域 fixture 与 `@pytest.mark.parametrize` 覆盖边界和失败场景（`None`、零值/空值、时区、回滚）；仅隔离外部 I/O 边界，不 mock 内部辅助实现。
