// =============================================================================
// 範例測試：登入功能驗證
// =============================================================================
import { allure } from 'allure-cypress';

describe('登入功能', { tags: ['@smoke', '@auth'] }, () => {
  beforeEach(() => {
    allure.feature('身份驗證');
    allure.story('使用者登入');
  });

  context('正常登入情境', () => {
    it('使用正確帳密應成功登入', () => {
      allure.severity('blocker');
      allure.description('使用有效的帳號密碼，驗證能成功進入系統');

      // 從 fixture 載入測試資料
      cy.fixture('user').then((user) => {
        allure.step('開啟登入頁', () => {
          cy.visit('/login');
        });

        allure.step('填入帳號密碼', () => {
          cy.get('[data-cy="email-input"]').type(user.email);
          cy.get('[data-cy="password-input"]').type(user.password, { log: false });
        });

        allure.step('點擊登入按鈕', () => {
          cy.get('[data-cy="login-btn"]').click();
        });

        allure.step('確認成功跳轉', () => {
          cy.url().should('include', '/dashboard');
          cy.get('[data-cy="welcome-message"]').should('contain', user.username);
        });
      });
    });
  });

  context('錯誤登入情境', () => {
    it('使用錯誤密碼應顯示錯誤訊息', () => {
      allure.severity('critical');
      allure.description('使用錯誤密碼嘗試登入，應顯示適當的錯誤提示');

      cy.visit('/login');
      cy.get('[data-cy="email-input"]').type('user@example.com');
      cy.get('[data-cy="password-input"]').type('wrongpassword', { log: false });
      cy.get('[data-cy="login-btn"]').click();

      cy.get('[data-cy="error-message"]')
        .should('be.visible')
        .and('contain', '帳號或密碼錯誤');
    });

    it('空白欄位不應送出表單', () => {
      allure.severity('normal');

      cy.visit('/login');
      cy.get('[data-cy="login-btn"]').click();

      cy.get('[data-cy="email-input"]')
        .should('have.attr', 'required');
    });
  });
});
