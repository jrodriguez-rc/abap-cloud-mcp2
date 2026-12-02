"! <p class="shorttext synchronized">MCP2 DDIC metadata abstraction</p>
"! Wraps DDIC metadata reads used by the schema builder. The field description
"! is a release-independent structure (no DFIES), so the interface is usable in
"! ABAP Cloud. ZCL_MCP2_DDIC_CLOUD implements it with RTTI and XCO.
INTERFACE zif_mcp2_ddic
  PUBLIC.

  TYPES:
    "! One flattened component of a DDIC structure or table
    BEGIN OF field,
      "! Component name (upper case)
      fieldname  TYPE string,
      "! DDIC built-in type (CHAR, NUMC, DATS, CURR, ...), STRU or TTYP
      datatype   TYPE string,
      "! ABAP internal type kind (C, N, D, T, I, P, ...)
      inttype    TYPE string,
      "! Data element, or the DDIC structure name for STRU components
      rollname   TYPE string,
      "! Alternative name of a nested structure (fallback for STRU)
      checktable TYPE string,
      "! Domain of the data element, when it has one
      domname    TYPE string,
      "! Length in characters (character-like) or bytes
      leng       TYPE i,
      "! Output length
      outputlen  TYPE i,
      "! Key field of a database table
      keyflag    TYPE abap_bool,
      "! Short field label
      scrtext_s  TYPE string,
      "! Medium field label
      scrtext_m  TYPE string,
      "! Long field label
      scrtext_l  TYPE string,
      "! Short description of the data element
      fieldtext  TYPE string,
    END OF field,
    fields TYPE STANDARD TABLE OF field WITH EMPTY KEY.

  "! <p class="shorttext synchronized">Get fields of a DDIC structure or table</p>
  "! Includes are flattened; the result never contains .INCLUDE rows.
  "! @parameter structure_name      | DDIC structure/table name
  "! @parameter result              | Field descriptions
  "! @raising   zcx_mcp2_ddic_error | Structure not found or internal error
  METHODS get_structure_fields
    IMPORTING structure_name TYPE string
    RETURNING VALUE(result)  TYPE fields
    RAISING   zcx_mcp2_ddic_error.

  "! <p class="shorttext synchronized">Get fixed domain values</p>
  "! Returns the fixed values (lower limits) of a domain. Returns an empty
  "! table when domain_name is initial or has no fixed values.
  "! @parameter domain_name | DDIC domain name
  "! @parameter result      | Fixed values (lower limits)
  METHODS get_domain_values
    IMPORTING domain_name   TYPE string
    RETURNING VALUE(result) TYPE string_table.

ENDINTERFACE.
