"! <p class="shorttext synchronized">MCP2 delete expired and stuck tasks</p>
"! ABAP Cloud replacement for report ZMCP2_CLEAR_TASKS. Deletes expired and
"! stuck MCP2 background tasks from ZMCP2_TASKS.
"! <ul>
"! <li>Periodic: register the class in an application job catalog entry
"! (IF_APJ_RT_RUN) and schedule a daily application job.</li>
"! <li>Manual: run it as console application (F9 in ADT).</li>
"! </ul>
CLASS zcl_mcp2_clear_tasks DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_apj_rt_run.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.


CLASS zcl_mcp2_clear_tasks IMPLEMENTATION.
  METHOD if_apj_rt_run~execute.
    zcl_mcp2_tasks=>delete_outdated_tasks( ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA(deleted) = zcl_mcp2_tasks=>delete_outdated_tasks( ).
    out->write( |Deleted { deleted } outdated task(s).| ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
