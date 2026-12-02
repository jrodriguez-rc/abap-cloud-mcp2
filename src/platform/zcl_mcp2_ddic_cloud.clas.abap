"! <p class="shorttext synchronized">MCP2 DDIC metadata - ABAP Cloud impl</p>
"! ABAP Cloud implementation of ZIF_MCP2_DDIC using only released APIs:
"! RTTI for the component layout and XCO (XCO_CP_ABAP_DICTIONARY) for
"! data element labels, built-in types, domains, fixed values and table keys.
"! Replaces the classic DDIF_FIELDINFO_GET / DD_DOMVALUES_GET implementation.
CLASS zcl_mcp2_ddic_cloud DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_mcp2_ddic.

  PRIVATE SECTION.
    "! <p class="shorttext synchronized">Describe one flattened component</p>
    "! @parameter component | RTTI component (included view)
    "! @parameter db_table  | XCO table handle, unbound for structures
    "! @parameter result    | Field description
    METHODS describe_component
      IMPORTING component     TYPE abap_componentdescr
                db_table      TYPE REF TO if_xco_database_table OPTIONAL
      RETURNING VALUE(result) TYPE zif_mcp2_ddic=>field.

    "! <p class="shorttext synchronized">Enrich a field from its data element</p>
    "! Labels, domain and DDIC built-in type. Silently keeps the RTTI
    "! values when the data element cannot be read.
    "! @parameter field | Field description to enrich
    METHODS read_data_element
      CHANGING field TYPE zif_mcp2_ddic=>field.

    "! <p class="shorttext synchronized">DDIC built-in type for an ABAP type kind</p>
    "! @parameter type_kind | RTTI type kind
    "! @parameter result    | DDIC built-in type, empty when unknown
    METHODS map_type_kind
      IMPORTING type_kind     TYPE abap_typekind
      RETURNING VALUE(result) TYPE string.
ENDCLASS.


CLASS zcl_mcp2_ddic_cloud IMPLEMENTATION.
  METHOD zif_mcp2_ddic~get_structure_fields.
    DATA type TYPE REF TO cl_abap_typedescr.
    DATA(name) = to_upper( structure_name ).

    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = name
                                         RECEIVING  p_descr_ref    = type
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0 OR type IS NOT BOUND OR type->kind <> cl_abap_typedescr=>kind_struct.
      zcx_mcp2_ddic_error=>raise( |Structure not found: { structure_name }| ) ##NO_TEXT.
    ENDIF.

    " Key flags only exist for database tables (names up to 16 characters).
    DATA db_table TYPE REF TO if_xco_database_table.
    IF strlen( name ) <= 16.
      TRY.
          DATA(candidate) = xco_cp_abap_dictionary=>database_table( CONV #( name ) ).
          IF candidate->exists( ) = abap_true.
            db_table = candidate.
          ENDIF.
        CATCH cx_root ##CATCH_ALL.
          CLEAR db_table.
      ENDTRY.
    ENDIF.

    DATA(struct) = CAST cl_abap_structdescr( type ).
    DATA(components) = struct->get_included_view( ).
    LOOP AT components INTO DATA(component).
      APPEND describe_component( component = VALUE #( name = component-name
                                                       type = component-type )
                                 db_table  = db_table ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_mcp2_ddic~get_domain_values.
    IF domain_name IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        DATA(domain) = xco_cp_abap_dictionary=>domain( CONV #( to_upper( domain_name ) ) ).
        IF domain->exists( ) = abap_false.
          RETURN.
        ENDIF.
        DATA(lower_limits) = domain->fixed_values->all->get_lower_limits( ).
        LOOP AT lower_limits INTO DATA(lower_limit).
          APPEND CONV string( lower_limit ) TO result.
        ENDLOOP.
      CATCH cx_root ##CATCH_ALL.
        CLEAR result.
    ENDTRY.
  ENDMETHOD.

  METHOD describe_component.
    result-fieldname = component-name.
    result-inttype   = component-type->type_kind.

    CASE component-type->kind.
      WHEN cl_abap_typedescr=>kind_struct.
        result-datatype = `STRU`.
        IF component-type->is_ddic_type( ) = abap_true.
          result-rollname = component-type->get_relative_name( ).
        ENDIF.

      WHEN cl_abap_typedescr=>kind_table.
        result-datatype = `TTYP`.

      WHEN cl_abap_typedescr=>kind_elem.
        DATA(elem) = CAST cl_abap_elemdescr( component-type ).
        result-datatype  = map_type_kind( elem->type_kind ).
        result-outputlen = elem->output_length.
        CASE elem->type_kind.
          WHEN cl_abap_typedescr=>typekind_char OR cl_abap_typedescr=>typekind_num
            OR cl_abap_typedescr=>typekind_date OR cl_abap_typedescr=>typekind_time.
            result-leng = elem->length / cl_abap_char_utilities=>charsize.
          WHEN cl_abap_typedescr=>typekind_string OR cl_abap_typedescr=>typekind_xstring.
            result-leng = 0.
          WHEN OTHERS.
            result-leng = elem->length.
        ENDCASE.
        IF elem->is_ddic_type( ) = abap_true.
          result-rollname = elem->get_relative_name( ).
          read_data_element( CHANGING field = result ).
        ENDIF.
    ENDCASE.

    IF db_table IS BOUND.
      TRY.
          result-keyflag = db_table->field( CONV #( result-fieldname ) )->content( )->get_key_indicator( ).
        CATCH cx_root ##CATCH_ALL.
          result-keyflag = abap_false.
      ENDTRY.
    ENDIF.
  ENDMETHOD.

  METHOD read_data_element.
    TRY.
        DATA(data_element) = xco_cp_abap_dictionary=>data_element( CONV #( field-rollname ) ).
        IF data_element->exists( ) = abap_false.
          RETURN.
        ENDIF.
        DATA(content_handle) = data_element->content( ).
        DATA(content) = content_handle->get( ).
        field-scrtext_s = content-short_field_label-text.
        field-scrtext_m = content-medium_field_label-text.
        field-scrtext_l = content-long_field_label-text.
        field-fieldtext = content-short_description.

        IF content-data_type IS BOUND AND content-data_type->is_domain( ) = abap_true.
          field-domname = content-data_type->get_domain( )->name.
        ENDIF.

        IF content_handle->has_underlying_built_in_type( ) = abap_true.
          DATA(built_in) = content_handle->get_underlying_built_in_type( ).
          field-datatype = built_in->type.
          IF built_in->length > 0.
            field-leng = built_in->length.
          ENDIF.
        ENDIF.
      CATCH cx_root ##CATCH_ALL.
        " Not readable through XCO (e.g. not released): keep the RTTI view.
        RETURN.
    ENDTRY.
  ENDMETHOD.

  METHOD map_type_kind.
    CASE type_kind.
      WHEN cl_abap_typedescr=>typekind_char.       result = `CHAR`.
      WHEN cl_abap_typedescr=>typekind_num.        result = `NUMC`.
      WHEN cl_abap_typedescr=>typekind_date.       result = `DATS`.
      WHEN cl_abap_typedescr=>typekind_time.       result = `TIMS`.
      WHEN cl_abap_typedescr=>typekind_int1.       result = `INT1`.
      WHEN cl_abap_typedescr=>typekind_int2.       result = `INT2`.
      WHEN cl_abap_typedescr=>typekind_int.        result = `INT4`.
      WHEN cl_abap_typedescr=>typekind_int8.       result = `INT8`.
      WHEN cl_abap_typedescr=>typekind_packed.     result = `DEC`.
      WHEN cl_abap_typedescr=>typekind_float.      result = `FLTP`.
      WHEN cl_abap_typedescr=>typekind_decfloat16. result = `D16D`.
      WHEN cl_abap_typedescr=>typekind_decfloat34. result = `D34D`.
      WHEN cl_abap_typedescr=>typekind_string.     result = `STRING`.
      WHEN cl_abap_typedescr=>typekind_xstring.    result = `RAWSTRING`.
      WHEN cl_abap_typedescr=>typekind_hex.        result = `RAW`.
      WHEN OTHERS.                                 result = ``.
    ENDCASE.
  ENDMETHOD.

ENDCLASS.
