"! <p class="shorttext synchronized">MCP2 HTTP response - ABAP Cloud impl</p>
"! Wraps the released IF_WEB_HTTP_RESPONSE (HTTP service) into
"! ZIF_MCP2_HTTP_RESPONSE. Only ZCL_MCP2_HTTP_FACTORY instantiates this class;
"! all other code uses the interface.
CLASS zcl_mcp2_http_resp_web DEFINITION
  PUBLIC FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.
    INTERFACES zif_mcp2_http_response.

    "! <p class="shorttext synchronized">Wrap an HTTP service response</p>
    "! @parameter web_response | The HTTP service response object
    "! @parameter result       | The transport-neutral wrapper
    CLASS-METHODS create
      IMPORTING web_response  TYPE REF TO if_web_http_response
      RETURNING VALUE(result) TYPE REF TO zif_mcp2_http_response.

  PRIVATE SECTION.
    DATA web_response TYPE REF TO if_web_http_response.
ENDCLASS.


CLASS zcl_mcp2_http_resp_web IMPLEMENTATION.
  METHOD create.
    DATA instance TYPE REF TO zcl_mcp2_http_resp_web.

    instance = NEW #( ).
    instance->web_response = web_response.
    result = instance.
  ENDMETHOD.

  METHOD zif_mcp2_http_response~set_status.
    TRY.
        web_response->set_status( i_code = code ).
      CATCH cx_web_message_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD zif_mcp2_http_response~set_header.
    TRY.
        web_response->set_header_field( i_name  = name
                                        i_value = value ).
      CATCH cx_web_message_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD zif_mcp2_http_response~set_content_type.
    web_response->set_content_type( content_type ).
  ENDMETHOD.

  METHOD zif_mcp2_http_response~set_body.
    TRY.
        web_response->set_text( body ).
      CATCH cx_web_message_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
