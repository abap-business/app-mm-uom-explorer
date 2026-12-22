CLASS ltcl_app DEFINITION DEFERRED.
CLASS z2ui5_cl_mm_uom_explorer DEFINITION LOCAL FRIENDS ltcl_app.
CLASS ltcl_app DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS interaction FOR TESTING.
ENDCLASS.
CLASS ltcl_app IMPLEMENTATION.
  METHOD interaction.
    DATA(app) = NEW z2ui5_cl_mm_uom_explorer( ).
    app->example( ).
    app->refresh( ).
    cl_abap_unit_assert=>assert_equals( act = app->mv_type exp = `Success` ).
    cl_abap_unit_assert=>assert_not_initial( app->mt_result ).
    app->mv_qty = `invalid`.
    app->refresh( ).
    cl_abap_unit_assert=>assert_equals( act = app->mv_type exp = `Error` ).
    cl_abap_unit_assert=>assert_initial( app->mt_result ).
  ENDMETHOD.
ENDCLASS.
