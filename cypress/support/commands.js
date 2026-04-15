// =============================================================================
// 自訂 Cypress Commands
// =============================================================================
import { allure } from 'allure-cypress';

// ─── 登入指令 ─────────────────────────────────────────────────────────────────
/**
 * 透過 UI 登入
 * @example cy.login('user@example.com', 'password123')
 */
Cypress.Commands.add('login', (email, password) => {
  allure.step(`登入帳號: ${email}`, () => {
    cy.visit('/login');
    cy.get('[data-cy="email-input"]').type(email);
    cy.get('[data-cy="password-input"]').type(password, { log: false });
    cy.get('[data-cy="login-btn"]').click();
    cy.url().should('not.include', '/login');
  });
});

/**
 * 透過 API 登入（繞過 UI，速度更快）
 * @example cy.loginByApi('user@example.com', 'password123')
 */
Cypress.Commands.add('loginByApi', (email, password) => {
  cy.request({
    method: 'POST',
    url: '/api/auth/login',
    body: { email, password },
  }).then(({ body }) => {
    window.localStorage.setItem('authToken', body.token);
  });
});

// ─── 等待 API 指令 ────────────────────────────────────────────────────────────
/**
 * 攔截並等待 API 回應
 * @example cy.waitForApi('GET', '/api/users', 'getUsers').then(...)
 */
Cypress.Commands.add('waitForApi', (method, url, alias) => {
  cy.intercept(method, url).as(alias);
  return cy.wait(`@${alias}`);
});

// ─── Allure 附件指令 ──────────────────────────────────────────────────────────
/**
 * 截圖並附加到 Allure 報告
 * @example cy.screenshotToAllure('homepage-loaded')
 */
Cypress.Commands.add('screenshotToAllure', (name) => {
  cy.screenshot(name, { capture: 'fullPage' }).then(() => {
    allure.attachment(name, 'image/png');
  });
});
