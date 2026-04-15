// =============================================================================
// Cypress E2E Support File
// 此檔案在每個測試檔案執行前自動載入
// =============================================================================

import 'allure-cypress'; // 引入 Allure Cypress 整合

// 引入自訂 commands
import './commands';

// 全域錯誤處理：忽略特定已知錯誤，避免測試誤失敗
Cypress.on('uncaught:exception', (err, runnable) => {
  // 範例：忽略第三方腳本錯誤
  if (err.message.includes('ResizeObserver loop limit exceeded')) {
    return false;
  }
  // 其他錯誤照常拋出
  return true;
});

// 每次測試前的全域 beforeEach
beforeEach(() => {
  // 可在此加入全域前置動作，例如清除 cookies
  // cy.clearCookies();
  // cy.clearLocalStorage();
});
