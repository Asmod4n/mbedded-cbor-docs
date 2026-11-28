# Runs clang, docs.jq and check_form.mjs over test/form/<CASE>.hpp; check_form.mjs must fail and name each line of LINES.
execute_process(
  COMMAND ${CLANG} -std=c++26 -fsyntax-only -Xclang -ast-dump=json -Xclang -ast-dump-filter=cbor ${DIR}/${CASE}.hpp
  OUTPUT_FILE ${OUT}/form_${CASE}.ast.json
  RESULT_VARIABLE clang_status)
if(NOT clang_status EQUAL 0)
  message(FATAL_ERROR "clang failed on ${CASE}.hpp")
endif()
execute_process(
  COMMAND ${JQ} -n --rawfile src_${CASE} ${DIR}/${CASE}.hpp -f ${DOCS_JQ} ${OUT}/form_${CASE}.ast.json
  OUTPUT_FILE ${OUT}/form_${CASE}.docs.json
  ERROR_VARIABLE jq_error
  RESULT_VARIABLE jq_status)
if(NOT jq_status EQUAL 0)
  message(FATAL_ERROR "docs.jq failed on ${CASE}.hpp: ${jq_error}")
endif()
execute_process(
  COMMAND ${NODE} ${CHECK} ${SCHEMA} ${OUT}/form_${CASE}.docs.json
  ERROR_VARIABLE form_error
  RESULT_VARIABLE form_status)
if(form_status EQUAL 0)
  message(FATAL_ERROR "check_form.mjs accepted ${CASE}.hpp")
endif()
foreach(line IN LISTS LINES)
  string(FIND "${form_error}" "${CASE}.hpp:${line}:" at)
  if(at EQUAL -1)
    message(FATAL_ERROR "check_form.mjs did not name ${CASE}.hpp:${line}; it wrote: ${form_error}")
  endif()
endforeach()
