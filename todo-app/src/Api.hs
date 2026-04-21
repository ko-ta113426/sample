module Api (runApp) where

import Web.Scotty
import Data.Aeson (object, (.=), ToJSON)
import qualified Data.Aeson as A
import Network.HTTP.Types (status404, status400, status201)
import qualified Data.Text.Lazy as TL
import qualified Data.Text as T
import Control.Monad.IO.Class (liftIO)
import System.IO (hFlush, stdout)
import Types
import Storage

-- | エラーレスポンス
errorResponse :: TL.Text -> ActionM ()
errorResponse msg = do
  status status400
  json $ object ["error" .= TL.toStrict msg]

-- | 404 レスポンス
notFoundResponse :: ActionM ()
notFoundResponse = do
  status status404
  json $ object ["error" .= ("Not Found" :: T.Text)]

-- | アプリ起動
runApp :: Int -> IO ()
runApp port = do
  store <- newTodoStore
  putStrLn $ "🚀 TODO App is running on http://0.0.0.0:" ++ show port
  hFlush stdout

  scotty port $ do

    -- ========== API エンドポイント ==========

    -- GET /api/todos - すべてのTODOを取得
    get "/api/todos" $ do
      todos <- liftIO $ getAllTodos store
      json $ map todoToJSON todos

    -- POST /api/todos - 新しいTODOを作成
    post "/api/todos" $ do
      body <- jsonData :: ActionM A.Value
      case A.fromJSON body :: A.Result NewTodoRequest of
        A.Error err -> errorResponse (TL.pack err)
        A.Success req -> do
          let title = newTitle req
          if T.null (T.strip title)
            then errorResponse "Title cannot be empty"
            else do
              item <- liftIO $ createTodo store title
              status status201
              json (todoToJSON item)

    -- PUT /api/todos/:id - TODOを更新
    put "/api/todos/:id" $ do
      tid  <- pathParam "id" :: ActionM Int
      body <- jsonData :: ActionM A.Value
      case A.fromJSON body :: A.Result UpdateTodoRequest of
        A.Error err -> errorResponse (TL.pack err)
        A.Success req -> do
          result <- liftIO $ updateTodo store tid (updateTitle req) (updateStatus req)
          case result of
            Nothing   -> notFoundResponse
            Just item -> json (todoToJSON item)

    -- DELETE /api/todos/:id - TODOを削除
    delete "/api/todos/:id" $ do
      tid     <- pathParam "id" :: ActionM Int
      deleted <- liftIO $ deleteTodo store tid
      if deleted
        then json $ object ["message" .= ("Deleted successfully" :: T.Text)]
        else notFoundResponse

    -- PATCH /api/todos/:id/toggle - TODOのステータスをトグル
    patch "/api/todos/:id/toggle" $ do
      tid   <- pathParam "id" :: ActionM Int
      mItem <- liftIO $ getTodoById store tid
      case mItem of
        Nothing   -> notFoundResponse
        Just item -> do
          let newStatus = case todoStatus item of
                Active    -> Completed
                Completed -> Active
          result <- liftIO $ updateTodo store tid Nothing (Just newStatus)
          case result of
            Nothing      -> notFoundResponse
            Just updated -> json (todoToJSON updated)

    -- ========== 静的ファイル ==========

    -- GET / - メインページ (index.html)
    get "/" $ do
      setHeader "Content-Type" "text/html; charset=utf-8"
      file "static/index.html"

    -- GET /static/style.css
    get "/static/style.css" $ do
      setHeader "Content-Type" "text/css; charset=utf-8"
      file "static/style.css"

    -- GET /static/app.js
    get "/static/app.js" $ do
      setHeader "Content-Type" "application/javascript; charset=utf-8"
      file "static/app.js"

-- | TodoItem を JSON Value に変換
todoToJSON :: TodoItem -> A.Value
todoToJSON item = object
  [ "id"        .= todoId item
  , "title"     .= todoTitle item
  , "status"    .= todoStatus item
  , "createdAt" .= todoCreatedAt item
  ]
