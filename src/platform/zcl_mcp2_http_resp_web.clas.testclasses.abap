"! Only the wrapping contract is exercised: create() never dereferences its
"! input, so an unbound IF_WEB_HTTP_RESPONSE proves the wrapping happens.
"! The delegation methods are covered end to end through the HTTP service.
CLASS ltcl_http_resp_web DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS test_create_wraps FOR TESTING.
ENDCLASS.

CLASS ltcl_http_resp_web IMPLEMENTATION.
  METHOD test_create_wraps.
    DATA web_response TYPE REF TO if_web_http_response.
    DATA(result) = zcl_mcp2_http_resp_web=>create( web_response ).
    cl_abap_unit_assert=>assert_bound( result ).
  ENDMETHOD.
ENDCLASS.
