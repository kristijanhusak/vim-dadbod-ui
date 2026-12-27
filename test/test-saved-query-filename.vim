let s:suite = themis#suite('Saved query filenames with literal percent signs')
let s:expect = themis#helper('expect')

function! s:suite.before() abort
  call SetupTestDbs()
  let self.original_save_location = g:db_ui_save_location
  let g:db_ui_save_location = tempname().' saved queries'
endfunction

function! s:suite.after() abort
  call Cleanup()
  call delete(g:db_ui_save_location, 'rf')
  let g:db_ui_save_location = self.original_save_location
endfunction

function! s:suite.saves_and_reopens_query() abort
  runtime autoload/db_ui/utils.vim
  function! db_ui#utils#input(name, val)
    if a:name ==? 'Save as: '
      return 'test 100%.sql'
    endif
  endfunction

  :DBUI
  normal o3jojojo
  let lines = getline(1, '$')
  setlocal nomodified
  normal ,W

  let path = g:db_ui_save_location.'/dadbod_ui_test/test 100%.sql'
  call s:expect(filereadable(path)).to_be_true()
  call s:expect(expand('%:p')).to_equal(path)
  call s:expect(readfile(path)).to_equal(lines)
endfunction
