module Main (main) where

import Api (runApp)
import System.Environment (lookupEnv)
import Text.Read (readMaybe)

main :: IO ()
main = do
  portEnv <- lookupEnv "PORT"
  let port = case portEnv >>= readMaybe of
               Just p  -> p
               Nothing -> 3000
  putStrLn $ "🚀 TODO App is running on http://0.0.0.0:" ++ show port
  putStrLn   "   Press Ctrl+C to stop"
  runApp port
