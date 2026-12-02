"! XCO_CP only sees released SAP objects and customer objects in ABAP language
"! version "ABAP for Cloud Development". The SAP part uses ABAP_BOOLEAN
"! (released); the SDK part uses ZMCP2_SERVERS and ZMCP2_CORS_MODE, which only
"! pass once those DDIC objects have been switched to ABAP Cloud.
CLASS ltcl_ddic_cloud DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_mcp2_ddic.

    METHODS setup.
    METHODS test_domain_values_initial FOR TESTING.
    METHODS test_domain_values_released FOR TESTING.
    METHODS test_domain_values_own     FOR TESTING.
    METHODS test_domain_unknown        FOR TESTING.
    METHODS test_table_fields          FOR TESTING RAISING zcx_mcp2_ddic_error.
    METHODS test_not_found             FOR TESTING.
ENDCLASS.


CLASS ltcl_ddic_cloud IMPLEMENTATION.
  METHOD setup.
    cut = NEW zcl_mcp2_ddic_cloud( ).
  ENDMETHOD.

  METHOD test_domain_values_initial.
    cl_abap_unit_assert=>assert_initial( cut->get_domain_values( `` ) ).
  ENDMETHOD.

  METHOD test_domain_values_released.
    DATA(values) = cut->get_domain_values( `abap_boolean` ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( values ) ).
    cl_abap_unit_assert=>assert_table_contains( line  = `X`
                                                table = values ).
  ENDMETHOD.

  METHOD test_domain_values_own.
    DATA(values) = cut->get_domain_values( `zmcp2_cors_mode` ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( values ) ).
    cl_abap_unit_assert=>assert_table_contains( line  = `E`
                                                table = values ).
  ENDMETHOD.

  METHOD test_domain_unknown.
    cl_abap_unit_assert=>assert_initial( cut->get_domain_values( `ZMCP2_NO_SUCH_DOMAIN` ) ).
  ENDMETHOD.

  METHOD test_table_fields.
    DATA(fields) = cut->get_structure_fields( `ZMCP2_SERVERS` ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( fields ) ).

    DATA(area) = fields[ fieldname = `AREA` ].
    cl_abap_unit_assert=>assert_true( area-keyflag ).

    DATA(class) = fields[ fieldname = `CLASS` ].
    cl_abap_unit_assert=>assert_false( class-keyflag ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMCP2_CLASS_NAME`
                                        act = class-rollname ).
    cl_abap_unit_assert=>assert_equals( exp = `CHAR`
                                        act = class-datatype ).
    cl_abap_unit_assert=>assert_equals( exp = 30
                                        act = class-leng ).
    cl_abap_unit_assert=>assert_not_initial( class-scrtext_l ).
  ENDMETHOD.

  METHOD test_not_found.
    TRY.
        cut->get_structure_fields( `ZMCP2_NO_SUCH_STRUCTURE` ).
        cl_abap_unit_assert=>fail( `Expected structure-not-found` ) ##NO_TEXT.
      CATCH zcx_mcp2_ddic_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
