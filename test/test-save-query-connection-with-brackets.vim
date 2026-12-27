let s:suite = themis#suite('Save query for connection with brackets in the name')
let s:expect = themis#helper('expect')

function! s:suite.before() abort
  let g:dbs = [{'name': '[DEV] test', 'url': 'sqlite:'.fnamemodify('test/dadbod_ui_test.db', ':p') }]
endfunction

function s:suite.after() abort
  call delete(g:db_ui_save_location.'/[DEV] test', 'rf')
  call Cleanup()
endfunction

function! s:suite.should_list_and_open_saved_query()
  runtime autoload/db_ui/utils.vim
  function! db_ui#utils#input(name, val)
    if a:name ==? 'Save as: '
      return 'test-saved-query'
    endif
  endfunction

  :DBUI
  normal o3jojojo
  call s:expect(&filetype).to_equal('sql')
  normal ,W
  let saved_query = printf('%s/%s/%s', g:db_ui_save_location, '[DEV] test', 'test-saved-query')
  call s:expect(filereadable(saved_query)).to_be_true()
  bwipeout!
  :DBUI
  call s:expect(search('Saved queries (1)')).to_be_greater_than(0)
  norm oj
  call s:expect(getline('.')).to_equal('    '.g:db_ui_icons.saved_query.' test-saved-query')
  norm o
  call s:expect(&filetype).to_equal('sql')
  call s:expect(getline(1)).to_equal('SELECT * from "contacts" LIMIT 200;')
endfunction
