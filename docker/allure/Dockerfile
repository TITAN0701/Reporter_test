# =============================================================================
# Allure 報告產生器 Dockerfile
# 使用 openjdk（Allure CLI 需要 Java）+ allure-commandline
# =============================================================================
FROM openjdk:21-slim

# 安裝必要工具
RUN apt-get update && apt-get install -y \
    curl \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# 安裝 Allure CLI
ARG ALLURE_VERSION=2.27.0
RUN curl -fsSL https://github.com/allure-framework/allure2/releases/download/${ALLURE_VERSION}/allure-${ALLURE_VERSION}.tgz \
    | tar -xz -C /opt/ \
    && ln -s /opt/allure-${ALLURE_VERSION}/bin/allure /usr/local/bin/allure

WORKDIR /app

# 複製 history 保存腳本
COPY scripts/save-history.sh /usr/local/bin/save-history.sh
RUN chmod +x /usr/local/bin/save-history.sh

# 產生報告的啟動腳本
CMD ["sh", "-c", "\
  echo '📊 儲存歷史趨勢資料...'; \
  save-history.sh; \
  echo '📊 產生 Allure 報告...'; \
  allure generate /app/allure-results --clean -o /app/allure-report; \
  echo '✅ 報告產生完成！'; \
"]
