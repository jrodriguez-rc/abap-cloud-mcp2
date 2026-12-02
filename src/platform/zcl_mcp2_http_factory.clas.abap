"! <p class="shorttext synchronized">MCP2 HTTP wrapper factory (ABAP Cloud)</p>
"! The single place in the codebase that knows about the HTTP framework.
"! ZCL_MCP2_HTTP_HANDLER calls this factory once per request to wrap the
"! released IF_WEB_HTTP_REQUEST / IF_WEB_HTTP_RESPONSE of an HTTP service into
"! ZIF_MCP2_HTTP_REQUEST / ZIF_MCP2_HTTP_RESPONSE. Everything below the handler
"! uses only the interfaces.
CLASS zcl_mcp2_http_factory DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    "! <p class="shorttext synchronized">Wrap an HTTP service request</p>
    "! @parameter web_request | HTTP service request object
    "! @parameter result      | Transport-neutral request wrapper
    CLASS-METHODS create_request
      IMPORTING web_request   TYPE REF TO if_web_http_request
      RETURNING VALUE(result) TYPE REF TO zif_mcp2_http_request.

    "! <p class="shorttext synchronized">Wrap an HTTP service response</p>
    "! @parameter web_response | HTTP service response object
    "! @parameter result       | Transport-neutral response wrapper
    CLASS-METHODS create_response
      IMPORTING web_response  TYPE REF TO if_web_http_response
      RETURNING VALUE(result) TYPE REF TO zif_mcp2_http_response.

ENDCLASS.


CLASS zcl_mcp2_http_factory IMPLEMENTATION.
  METHOD create_request.
    result = zcl_mcp2_http_req_web=>create( web_request ).
  ENDMETHOD.

  METHOD create_response.
    result = zcl_mcp2_http_resp_web=>create( web_response ).
  ENDMETHOD.

ENDCLASS.
