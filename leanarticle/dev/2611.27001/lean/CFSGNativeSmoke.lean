import Certificates.Data.CFSGNative.Th.Core
import CFSG.Certificates.Kernel.Common.Repo

/- A destination loader check, not a mathematical proof or upstream build. -/
open Lean Elab Command

#eval do
  let entries := CFSG.Sporadic.Th.Native.decodeEntries "2 2\n1 0\n0 1\n"
  unless entries == [1, 0, 0, 1] do
    throw (IO.userError "native matrix text parser returned unexpected entries")
  let rows := CFSG.Sporadic.Th.Native.rowsOf "2 2\n1 0\n0 1\n"
  unless rows.size == 248 && rows[0]!.w0 == 9 && rows[1]!.isZero do
    throw (IO.userError "native matrix row parser returned unexpected padded rows")
  IO.println "NATIVE_MATRIX_PARSER_SUCCESS"

#kc_repo run_cmd do
  let actual : System.FilePath ← CFSG.KC.dataRoot
  let expected := (System.FilePath.mk (← getFileName)).parent.getD "."
  unless actual == expected do
    throwError "current-file data root mismatch: {actual} versus {expected}"
  logInfo m!"CURRENT_FILE_DATA_ROOT_SUCCESS {actual}"
