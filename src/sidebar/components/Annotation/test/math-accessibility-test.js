import { checkAccessibility, mount } from '@hypothesis/frontend-testing';
import axe from 'axe-core';

import { ServiceContext } from '../../../service-context';
import AnnotationQuote from '../AnnotationQuote';

function savedQuote(normalizedQuote) {
  return (
    <ServiceContext.Provider value={{ get: () => ({}) }}>
      <AnnotationQuote
        quote="flattened raw capture"
        normalizedQuote={normalizedQuote}
        isSaved={true}
      />
    </ServiceContext.Provider>
  );
}

describe('MathJax accessibility in saved annotation quotes', () => {
  for (const tex of [
    'x^2',
    'x^3',
    String.raw`\frac{a_i}{b}`,
    String.raw`\text{"A \&amp; B"}`,
    String.raw`\text{\$'s}`,
  ]) {
    it(`exposes the exact mathematical expression ${tex}`, () => {
      const wrapper = mount(
        savedQuote(`The formula \\(${tex}\\) is selected.`),
        {
          connected: true,
        },
      );
      const svg = wrapper.getDOMNode().querySelector('svg[role="img"]');
      assert.exists(svg);
      axe.setup(document);
      try {
        assert.equal(axe.commons.text.accessibleText(svg), tex);
      } finally {
        axe.teardown();
      }
    });
  }

  it(
    'passes the WCAG accessibility checks with actual inline and display mathematics',
    checkAccessibility({
      content: () =>
        savedQuote(String.raw`The relation \(x^2+y^2=z^2\) gives

$$\frac{a_i}{b}$$`),
    }),
  );
});
