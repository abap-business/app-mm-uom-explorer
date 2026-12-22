# Unit Conversion Explorer

**[Open the browser demo](https://abap-business.github.io/app-mm-uom-explorer/)** · No SAP login required.

Trace a quantity through material-specific ratios and rounding. Enter ratios as numerator/denominator for one material. Use a decimal point. Ties round away from zero.

Start with the prefilled example. Change **Quantity** to `36` and
choose **Convert**. Look for **Converted: 3.000 BOX**. Choose **Example** to reset.

## Installation

Install [abap2UI5](https://github.com/abap2UI5/abap2UI5) and
[abap-mm-uom-explain](https://github.com/abap-business/abap-mm-uom-explain) with abapGit.
Install this repository separately and start `Z2UI5_CL_MM_UOM_EXPLORER` in abap2UI5.
The default example reads and posts no SAP records.
Use sample data in the demo. Refreshing the page clears the session.

## Start with an authorized snapshot

In a calling abap2UI5 app, pass a reader implementing the library's local
business-api subset. Use the optional Standard ABAP reader with your own
authorization policy, or supply another implementation. The [unit test](src/z2ui5_cl_mm_uom_explorer.clas.testclasses.abap)
shows the in-memory equivalent.

```abap
DATA(app) = NEW z2ui5_cl_mm_uom_explorer( ).
DATA(problem) = app->load( reader = reader material = `A` base_unit = `EA`
                          source = `BOX` target = `EA` quantity = 2 ).
IF problem IS INITIAL.
  client->nav_app_call( app ).
ELSE.
  client->message_box_display( problem ).
ENDIF.
```

The reader is used once before navigation. The user can edit the snapshot
without posting changes. **Example** replaces it with the original sample.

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
