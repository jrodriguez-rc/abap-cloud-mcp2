"! <p class="shorttext synchronized">MCP2 demo background task (bgPF)</p>
"! Background worker for ZCL_MCP2_DEMO_WF, run by the background processing
"! framework (bgPF) instead of a classic SUBMIT VIA JOB. It deliberately takes
"! about 15 seconds so an MCP client can observe task progress by polling.
"! Uncontrolled transaction: each step commits so progress is visible.
CLASS zcl_mcp2_demo_task_op DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_bgmc_op_single_tx_uncontr.

    "! <p class="shorttext synchronized">Create the operation for one task</p>
    "! @parameter task_id | Task to drive to completion
    METHODS constructor
      IMPORTING task_id TYPE sysuuid_c32.

  PRIVATE SECTION.
    CONSTANTS steps TYPE i VALUE 3.

    DATA task_id TYPE sysuuid_c32.
ENDCLASS.


CLASS zcl_mcp2_demo_task_op IMPLEMENTATION.
  METHOD constructor.
    me->task_id = task_id.
  ENDMETHOD.

  METHOD if_bgmc_op_single_tx_uncontr~execute.
    TRY.
        DO steps TIMES.
          WAIT UP TO 5 SECONDS.

          IF zcl_mcp2_tasks=>get_status( task_id ) = zif_mcp2_const=>task_statuses-cancelled.
            RETURN.
          ENDIF.

          zcl_mcp2_tasks=>update_status(
            task_id = task_id
            status  = zif_mcp2_const=>task_statuses-working
            message = |Demo report progress: { sy-index } of { steps } steps| ) ##NO_TEXT.
          COMMIT WORK.
        ENDDO.

        DATA(payload) = NEW zcl_mcp2_resp_task_payload( ).
        payload->add_text( `Report finished: all demo rows processed.` ) ##NO_TEXT.
        zcl_mcp2_tasks=>complete( task_id = task_id
                                  result  = payload ).
        COMMIT WORK.
      CATCH zcx_mcp2_error zcx_mcp2_ajson_error INTO DATA(worker_error).
        TRY.
            zcl_mcp2_tasks=>fail( task_id = task_id
                                  message = worker_error->get_text( ) ).
            COMMIT WORK.
          CATCH zcx_mcp2_error ##NO_HANDLER.
            " The task may already have been cancelled or otherwise completed.
        ENDTRY.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
