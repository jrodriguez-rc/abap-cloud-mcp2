"! <p class="shorttext synchronized">MCP2 HTTP request - ABAP Cloud impl</p>
"! Wraps the released IF_WEB_HTTP_REQUEST (HTTP service) into
"! ZIF_MCP2_HTTP_REQUEST. Only ZCL_MCP2_HTTP_FACTORY instantiates this class;
"! all other code uses the interface.
CLASS zcl_mcp2_http_req_web DEFINITION
  PUBLIC FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.
    INTERFACES zif_mcp2_http_request.

    "! <p class="shorttext synchronized">Wrap an HTTP service request</p>
    "! @parameter web_request | The HTTP service request object
    "! @parameter result      | The transport-neutral wrapper
    CLASS-METHODS create
      IMPORTING web_request   TYPE REF TO if_web_http_request
      RETURNING VALUE(result) TYPE REF TO zif_mcp2_http_request.

  PRIVATE SECTION.
    DATA web_request TYPE REF TO if_web_http_request.
ENDCLASS.


CLASS zcl_mcp2_http_req_web IMPLEMENTATION.
  METHOD create.
    DATA instance TYPE REF TO zcl_mcp2_http_req_web.

    instance = NEW #( ).
    instance->web_request = web_request.
    result = instance.
  ENDMETHOD.

  METHOD zif_mcp2_http_request~get_method.
    TRY.
        result = web_request->get_method( ).
      CATCH cx_web_message_error.
        CLEAR result.
    ENDTRY.
  ENDMETHOD.

  METHOD zif_mcp2_http_request~get_header.
    TRY.
        result = web_request->get_header_field( name ).
      CATCH cx_web_message_error.
        CLEAR result.
    ENDTRY.
  ENDMETHOD.

  METHOD zif_mcp2_http_request~get_header_names.
    TRY.
        DATA(fields) = web_request->get_header_fields( ).
      CATCH cx_web_message_error.
        RETURN.
    ENDTRY.
    LOOP AT fields INTO DATA(field).
      APPEND field-name TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_mcp2_http_request~get_path.
    " Path below the HTTP service node, e.g. /<area>/<server>.
    TRY.
        result = web_request->get_header_field( '~path_info' ).
      CATCH cx_web_message_error.
        CLEAR result.
    ENDTRY.
  ENDMETHOD.

  METHOD zif_mcp2_http_request~get_body.
    TRY.
        result = web_request->get_text( ).
      CATCH cx_web_message_error.
        CLEAR result.
    ENDTRY.
  ENDMETHOD.

  METHOD zif_mcp2_http_request~get_origin.
    TRY.
        result = web_request->get_header_field( 'origin' ).
      CATCH cx_web_message_error.
        CLEAR result.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
