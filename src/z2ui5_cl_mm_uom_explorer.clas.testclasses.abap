CLASS ltcl_app DEFINITION DEFERRED.
CLASS z2ui5_cl_mm_uom_explorer DEFINITION LOCAL FRIENDS ltcl_app.
CLASS ltcl_app DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS reader FOR TESTING.
    METHODS interaction FOR TESTING.
ENDCLASS.
CLASS ltcl_app IMPLEMENTATION.
  METHOD reader.
    DATA(app) = NEW z2ui5_cl_mm_uom_explorer( ).
    DATA(reader) = NEW zcl_bus_uom_memory( ).
    reader->t_marm = VALUE #( ( matnr = 'A' meinh = 'EA' umrez = 1 umren = 1 )
                              ( matnr = 'A' meinh = 'BOX' umrez = 12 umren = 1 ) ).
    DATA(problem) = app->load( reader = reader material = `A` base_unit = `EA`
                          source = `BOX` target = `EA` quantity = 2 ).
    cl_abap_unit_assert=>assert_initial( problem ).
    cl_abap_unit_assert=>assert_char_cp( act = app->mv_status exp = `*24.000 EA*` ).
  ENDMETHOD.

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
