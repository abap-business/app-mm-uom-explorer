# Unit Conversion Explorer

**[Open the browser demo](https://abap-business.github.io/app-mm-uom-explorer/)** · No SAP login required.

Trace a quantity through material-specific ratios and rounding. Enter ratios as numerator/denominator for one material. Use a decimal point. Ties round away from zero.

Start with the prefilled example. Change **Quantity** to `36` and
choose **Convert**. Look for **Converted: 3.000 BOX**. Choose **Example** to reset.

## Installation

Install [abap2UI5](https://github.com/abap2UI5/abap2UI5) and
[abap-mm-uom-explain](https://github.com/abap-business/abap-mm-uom-explain) with abapGit.
Install this repository separately and start `Z2UI5_CL_MM_UOM_EXPLORER` in abap2UI5.
The app works with manual inputs only. No SAP records are read or posted.
Use sample data in the demo. Refreshing the page clears the session.

## Checks and browser build

With Node.js 22 and Git, run `npm ci` and `npm test` at the root.
The Pages build transpiles pinned ABAP sources and loads OpenUI5 from its CDN.
It uses the [PDF editor](https://github.com/abap-documents/app-pdf-form-editor)
browser bootstrap and webpack configuration (MIT, see web/LICENSE).

```sh
cd web
npm ci
npm run build
npx playwright install chromium
npm test
npm run serve
```
