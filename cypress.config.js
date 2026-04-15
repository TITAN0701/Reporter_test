const { defineConfig } = require('cypress');
const { allureCypress } = require('allure-cypress/reporter');

module.exports = defineConfig({
  e2e: {
    // 測試檔案路徑
    specPattern: 'cypress/e2e/**/*.cy.{js,jsx,ts,tsx}',
    baseUrl: 'https://example.com',

    // 截圖與影片設定
    screenshotsFolder: 'cypress/screenshots',
    videosFolder: 'cypress/videos',
    screenshotOnRunFailure: true,
    video: true,
    videoCompression: 32,

    // 測試逾時設定
    defaultCommandTimeout: 10000,
    pageLoadTimeout: 30000,
    requestTimeout: 10000,
    responseTimeout: 30000,

    // 重試設定（CI 環境下自動重試）
    retries: {
      runMode: 2,     // docker / CI 中重試 2 次
      openMode: 0,    // 本機開發不重試
    },

    viewportWidth: 1280,
    viewportHeight: 720,

    setupNodeEvents(on, config) {
      // 整合 Allure Reporter
      allureCypress(on, config, {
        resultsDir: './allure-results',
        // 加入環境資訊，會顯示在 Allure 報告中
        environmentInfo: {
          Environment: config.env.ENVIRONMENT || 'local',
          BaseUrl: config.baseUrl,
          Browser: config.browser?.name || 'unknown',
          NodeVersion: process.version,
        },
      });

      return config;
    },
  },

  // 環境變數（可透過 --env 或 cypress.env.json 覆寫）
  env: {
    ENVIRONMENT: 'local',
    allure: true,
    allureResultsPath: 'allure-results',
  },
});
