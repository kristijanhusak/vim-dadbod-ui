let s:suite = themis#suite('jq query mappings')
let s:expect = themis#helper('expect')

function! s:suite.before_each() abort
  let s:json_path = tempname().'.json'
  call writefile(['{}'], s:json_path)
  let g:dbs = [{'name': 'jq test', 'url': 'jq:'.s:json_path}]
endfunction

function! s:suite.after_each() abort
  unlet! g:db_ui_disable_mappings_jq
  call Cleanup()
  call delete(s:json_path)
endfunction

function! s:open_jq_query() abort
  DBUI
  normal ojo
  call s:expect(&filetype).to_equal('jq')
endfunction

function! s:suite.should_map_query_actions() abort
  call s:open_jq_query()
  call s:expect(maparg(',W', 'n')).to_equal('<Plug>(DBUI_SaveQuery)')
  call s:expect(maparg(',E', 'n')).to_equal('<Plug>(DBUI_EditBindParameters)')
  call s:expect(maparg(',S', 'n')).to_equal('<Plug>(DBUI_ExecuteQuery)')
  call s:expect(maparg(',S', 'v')).to_equal('<Plug>(DBUI_ExecuteQuery)')
endfunction

function! s:suite.should_leave_standalone_jq_buffers_untouched() abort
  enew
  setfiletype jq
  call s:expect(maparg(',W', 'n')).to_be_empty()
  call s:expect(maparg(',S', 'n')).to_be_empty()
  call s:expect(maparg(',S', 'v')).to_be_empty()
endfunction

function! s:suite.should_honor_the_jq_mapping_opt_out() abort
  let g:db_ui_disable_mappings_jq = 1
  call s:open_jq_query()
  call s:expect(maparg(',W', 'n')).to_be_empty()
  call s:expect(maparg(',S', 'n')).to_be_empty()
  call s:expect(maparg(',S', 'v')).to_be_empty()
endfunction
