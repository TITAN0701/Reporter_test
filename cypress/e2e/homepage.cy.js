// =============================================================================
// 範例測試：首頁功能驗證
// Allure 標籤說明：
//   @allure.label.feature  → 功能模組
//   @allure.label.story    → 使用者故事
//   @allure.label.severity → 嚴重等級 (blocker/critical/normal/minor/trivial)
// =============================================================================
import { allure } from 'allure-cypress';

describe('首頁功能', { tags: ['@smoke', '@homepage'] }, () => {
  beforeEach(() => {
    // 設定 Allure 報告元資料
    allure.feature('首頁');
    allure.story('頁面基本功能驗證');
    allure.owner('QA Team');

    cy.visit('/');
  });

  it('應正確載入首頁標題', () => {
    allure.severity('critical');
    allure.description('驗證首頁標題文字是否正確顯示');

    cy.title().should('not.be.empty');
    cy.get('h1').should('be.visible');
  });

  it('應能成功導航到各子頁面', () => {
    allure.severity('normal');
    allure.description('點擊導覽列連結，驗證頁面跳轉是否正常');

    allure.step('點擊導覽列', () => {
      cy.get('nav a').first().click();
    });

    allure.step('確認 URL 改變', () => {
      cy.url().should('not.eq', Cypress.config('baseUrl') + '/');
    });
  });

  it('應在行動裝置尺寸下正常顯示', () => {
    allure.severity('normal');
    allure.label('device', 'mobile');

    cy.viewport('iphone-14');
    cy.get('body').should('be.visible');
    cy.screenshotToAllure('mobile-homepage');
  });
});
