module Storage
  ( TodoStore
  , newTodoStore
  , getAllTodos
  , getTodoById
  , createTodo
  , updateTodo
  , deleteTodo
  ) where

import Control.Concurrent.STM
import Data.Map.Strict (Map)
import qualified Data.Map.Strict as Map
import Data.Text (Text)
import Data.Time (getCurrentTime, formatTime, defaultTimeLocale)
import Types

-- | TODOストアの状態
data StoreState = StoreState
  { storeItems  :: Map TodoId TodoItem
  , storeNextId :: TodoId
  }

-- | TODOストア (STMを使ったスレッドセーフなインメモリストア)
type TodoStore = TVar StoreState

-- | 初期ストアを作成
newTodoStore :: IO TodoStore
newTodoStore = newTVarIO $ StoreState
  { storeItems  = Map.empty
  , storeNextId = 1
  }

-- | すべてのTODOを取得
getAllTodos :: TodoStore -> IO [TodoItem]
getAllTodos store = do
  state <- readTVarIO store
  return $ Map.elems (storeItems state)

-- | IDでTODOを取得
getTodoById :: TodoStore -> TodoId -> IO (Maybe TodoItem)
getTodoById store tid = do
  state <- readTVarIO store
  return $ Map.lookup tid (storeItems state)

-- | 新しいTODOを作成
createTodo :: TodoStore -> Text -> IO TodoItem
createTodo store title = do
  now <- getCurrentTime
  let createdAt = formatTime defaultTimeLocale "%Y-%m-%dT%H:%M:%SZ" now
  atomically $ do
    state <- readTVar store
    let tid  = storeNextId state
        item = TodoItem
          { todoId        = tid
          , todoTitle     = title
          , todoStatus    = Active
          , todoCreatedAt = read (show createdAt)
          }
        newState = state
          { storeItems  = Map.insert tid item (storeItems state)
          , storeNextId = tid + 1
          }
    writeTVar store newState
    return item

-- | TODOを更新
updateTodo :: TodoStore -> TodoId -> Maybe Text -> Maybe TodoStatus -> IO (Maybe TodoItem)
updateTodo store tid mTitle mStatus = do
  atomically $ do
    state <- readTVar store
    case Map.lookup tid (storeItems state) of
      Nothing   -> return Nothing
      Just item -> do
        let updated = item
              { todoTitle  = maybe (todoTitle item)  id mTitle
              , todoStatus = maybe (todoStatus item) id mStatus
              }
            newState = state
              { storeItems = Map.insert tid updated (storeItems state)
              }
        writeTVar store newState
        return (Just updated)

-- | TODOを削除
deleteTodo :: TodoStore -> TodoId -> IO Bool
deleteTodo store tid = do
  atomically $ do
    state <- readTVar store
    if Map.member tid (storeItems state)
      then do
        let newState = state
              { storeItems = Map.delete tid (storeItems state)
              }
        writeTVar store newState
        return True
      else return False
