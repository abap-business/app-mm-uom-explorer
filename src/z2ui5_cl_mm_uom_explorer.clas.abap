CLASS z2ui5_cl_mm_uom_explorer DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.
    TYPES: BEGIN OF ty_row,
             a TYPE string,
             b TYPE string,
             c TYPE string,
             d TYPE string,
           END OF ty_row.
    DATA mt_result TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    DATA mv_status TYPE string.
    DATA mv_type TYPE string.
    DATA mv_qty TYPE string.
    DATA mv_base TYPE string.
    DATA mv_src TYPE string.
    DATA mv_from_ratio TYPE string.
    DATA mv_dst TYPE string.
    DATA mv_to_ratio TYPE string.
    DATA mv_places TYPE string.

    DATA mv_origin TYPE string.
    METHODS load
      IMPORTING reader TYPE REF TO zif_bus_uom_reader
                material TYPE string base_unit TYPE string source TYPE string target TYPE string
                quantity TYPE zcl_bus_mm_uom_explain=>ty_quantity places TYPE i DEFAULT 3
      RETURNING VALUE(problem) TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.
    METHODS example.
    METHODS refresh.
    METHODS view_display.
ENDCLASS.

CLASS z2ui5_cl_mm_uom_explorer IMPLEMENTATION.
  METHOD load.
    IF base_unit IS INITIAL OR strlen( base_unit ) > 3.
      problem = `Supply the material base unit.`.
      RETURN.
    ENDIF.
    DATA(snapshot) = zcl_bus_mm_uom_explain_api=>read(
      reader = reader material = material source = source target = target quantity = quantity places = places ).
    IF snapshot-error IS NOT INITIAL.
      problem = snapshot-error.
      RETURN.
    ENDIF.
    mv_base = base_unit.
    mv_src = source.
    mv_dst = target.
    mv_from_ratio = |{ snapshot-source-numerator }/{ snapshot-source-denominator }|.
    mv_to_ratio = |{ snapshot-target-numerator }/{ snapshot-target-denominator }|.
    mv_qty = |{ quantity NUMBER = RAW SIGN = LEFT }|.
    mv_places = |{ places }|.
    mv_origin = |Material { material } · Editable snapshot · No posting|.
    refresh( ).
    IF mv_type = `Error`.
      problem = mv_status.
    ENDIF.
  ENDMETHOD.

  METHOD z2ui5_if_app~main.
    me->client = client.
    IF client->check_on_init( ).
      IF mv_origin IS INITIAL.
        example( ).
      ENDIF.
      refresh( ).
    ELSE.
      CASE client->get_event( ).
        WHEN `EXAMPLE`.
          example( ).
          refresh( ).
        WHEN `RUN`.
          refresh( ).
      ENDCASE.
    ENDIF.
    view_display( ).
  ENDMETHOD.

  METHOD example.
    mv_origin = `Interactive example · No SAP connection · Changes stay in this session`.
    mv_qty = |25|.
    mv_base = |EA|.
    mv_src = |EA|.
    mv_from_ratio = |1/1|.
    mv_dst = |BOX|.
    mv_to_ratio = |12/1|.
    mv_places = |2|.
  ENDMETHOD.

  METHOD refresh.
    CLEAR mt_result.
    mv_type = `Error`.
    TRY.
        DATA source TYPE zcl_bus_mm_uom_explain=>ty_unit.
        DATA target TYPE zcl_bus_mm_uom_explain=>ty_unit.
        FIND REGEX `^-?[0-9]{1,6}([.][0-9]{1,3})?$` IN mv_qty.
        IF sy-subrc <> 0 OR strlen( mv_places ) <> 1 OR mv_places CN '0123' OR mv_base IS INITIAL.
          mv_status = `Use up to six digits and three decimals, a base unit and precision 0 to 3.`.
          RETURN.
        ENDIF.
        DATA ratios TYPE string_table.
        DATA terms TYPE string_table.
        ratios = VALUE #( ( mv_from_ratio ) ( mv_to_ratio ) ).
        LOOP AT ratios INTO DATA(ratio).
          FIND REGEX `^[0-9]{1,5}/[0-9]{1,5}$` IN ratio.
          IF sy-subrc <> 0.
            mv_status = `Enter ratios as 1/1 or 12/1.`.
            RETURN.
          ENDIF.
        ENDLOOP.
        SPLIT mv_from_ratio AT `/` INTO TABLE terms.
        source = VALUE #( code = to_upper( mv_src ) numerator = terms[ 1 ] denominator = terms[ 2 ] ).
        SPLIT mv_to_ratio AT `/` INTO TABLE terms.
        target = VALUE #( code = to_upper( mv_dst ) numerator = terms[ 1 ] denominator = terms[ 2 ] ).
        IF ( source-code = to_upper( mv_base ) AND source-numerator <> source-denominator ) OR
           ( target-code = to_upper( mv_base ) AND target-numerator <> target-denominator ).
          mv_status = `The base unit must have a one-to-one ratio.`.
          RETURN.
        ENDIF.
        DATA(result) = zcl_bus_mm_uom_explain=>convert( quantity = CONV #( mv_qty ) places = CONV i( mv_places ) source = source target = target ).
        mv_status = |Converted: { result-converted DECIMALS = 3 } { target-code }|.
        mt_result = VALUE #(
          ( a = `Input` b = mv_qty c = source-code )
          ( a = |Multiply by { mv_from_ratio }| b = |{ result-base_quantity }| c = to_upper( mv_base ) )
          ( a = |Divide by { mv_to_ratio }| b = |{ result-before_rounding }| c = target-code )
          ( a = |Rounded to { mv_places } decimals| b = |{ result-converted }| c = target-code ) ).
        IF result-error IS NOT INITIAL.
          mv_status = result-error.
          CLEAR mt_result.
          RETURN.
        ENDIF.
        mv_type = `Success`.
      CATCH cx_root INTO DATA(error).
        CLEAR mt_result.
        mv_status = error->get_text( ).
    ENDTRY.
  ENDMETHOD.

  METHOD view_display.
    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA node TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA body TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA grid TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA left TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA right TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA cell TYPE REF TO z2ui5_cl_ui5_view_builder.

    view = z2ui5_cl_ui5_view_builder=>factory( )->ele( n = `View` ns = `mvc`
        )->a( n = `xmlns` v = `sap.m`
        )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
        )->a( n = `xmlns:l` v = `sap.ui.layout`
        )->a( n = `displayBlock` v = `true`
        )->a( n = `height` v = `100%` ).
    page = view->ele( `Page`
        )->a( n = `title` v = `Unit Conversion Explorer`
        )->a( n = `showNavButton` b = client->check_app_prev_stack( )
        )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).
    node = page->ele( `subHeader` ).
    bar = node->ele( `OverflowToolbar` ).
    bar->tag( `Button`
        )->a( n = `text` v = `Example`
        )->a( n = `press` v = client->_event( `EXAMPLE` )
        )->a( n = `icon` v = `sap-icon://education` ).
    bar->tag( `ToolbarSpacer` ).
    bar->tag( `Button`
        )->a( n = `text` v = `Convert`
        )->a( n = `press` v = client->_event( `RUN` )
        )->a( n = `icon` v = `sap-icon://refresh`
        )->a( n = `type` v = `Emphasized` ).
    body = page->ele( `VBox`
        )->a( n = `class` v = `sapUiResponsiveContentPadding` ).
    body->tag( `Text`
        )->a( n = `text` v = client->_bind( mv_origin )
        )->a( n = `class` v = `sapUiSmallMarginBottom` ).
    body->tag( `MessageStrip`
        )->a( n = `text` v = client->_bind( mv_status )
        )->a( n = `type` v = client->_bind( mv_type )
        )->a( n = `showIcon` v = `true`
        )->a( n = `class` v = `sapUiSmallMarginBottom` ).
    grid = body->ele( n = `Grid` ns = `l`
        )->a( n = `defaultSpan` v = `XL6 L6 M12 S12`
        )->a( n = `hSpacing` v = `1`
        )->a( n = `vSpacing` v = `1`
        )->a( n = `containerQuery` v = `true` ).
    left = grid->ele( `Panel`
        )->a( n = `headerText` v = `Inputs` ).
    right = grid->ele( `Panel`
        )->a( n = `headerText` v = `Conversion steps` ).
    left->tag( `Text` )->a( n = `text` v = `Enter ratios as numerator/denominator for one material. Use a decimal point. Ties round away from zero.` ).
    left->tag( `Label`
        )->a( n = `text` v = `Quantity`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_qty )
        )->a( n = `width` v = `100%`
        )->a( n = `maxLength` v = `80` ).
    left->tag( `Label`
        )->a( n = `text` v = `Base unit`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_base )
        )->a( n = `width` v = `100%`
        )->a( n = `maxLength` v = `80` ).
    left->tag( `Label`
        )->a( n = `text` v = `Source unit`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_src )
        )->a( n = `width` v = `100%`
        )->a( n = `maxLength` v = `80` ).
    left->tag( `Label`
        )->a( n = `text` v = `Base units per source unit`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_from_ratio )
        )->a( n = `width` v = `100%`
        )->a( n = `maxLength` v = `80` ).
    left->tag( `Label`
        )->a( n = `text` v = `Target unit`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_dst )
        )->a( n = `width` v = `100%`
        )->a( n = `maxLength` v = `80` ).
    left->tag( `Label`
        )->a( n = `text` v = `Base units per target unit`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_to_ratio )
        )->a( n = `width` v = `100%`
        )->a( n = `maxLength` v = `80` ).
    left->tag( `Label`
        )->a( n = `text` v = `Decimal places`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_places )
        )->a( n = `width` v = `100%`
        )->a( n = `maxLength` v = `80` ).
    list = right->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_result )
        )->a( n = `growing` v = `true`
        )->a( n = `noDataText` v = `No results` ).
    node = list->ele( `columns` ).
    cell = node->ele( `Column` ).
    cell->tag( `Text` )->a( n = `text` v = `Step` ).
    cell = node->ele( `Column`
        )->a( n = `minScreenWidth` v = `Tablet`
        )->a( n = `demandPopin` v = `true` ).
    cell->tag( `Text` )->a( n = `text` v = `Quantity` ).
    cell = node->ele( `Column`
        )->a( n = `minScreenWidth` v = `Tablet`
        )->a( n = `demandPopin` v = `true` ).
    cell->tag( `Text` )->a( n = `text` v = `Unit` ).
    node = list->ele( `items` ).
    cell = node->ele( `ColumnListItem` ).
    node = cell->ele( `cells` ).
    node->tag( `Text` )->a( n = `text` v = `{A}` ).
    node->tag( `Text` )->a( n = `text` v = `{B}` ).
    node->tag( `Text` )->a( n = `text` v = `{C}` ).
    client->view_display( view->stringify( ) ).
  ENDMETHOD.
ENDCLASS.
