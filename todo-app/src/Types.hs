module Types
  ( TodoId
  , TodoItem(..)
  , NewTodoRequest(..)
  , UpdateTodoRequest(..)
  , TodoStatus(..)
  ) where

import Data.Aeson (ToJSON, FromJSON, toJSON, parseJSON, withText, withObject, (.:), (.:?), (.!=))
import GHC.Generics (Generic)
import Data.Text (Text)

-- | TODOアイテムのID型
type TodoId = Int

-- | TODOのステータス
data TodoStatus = Active | Completed
  deriving (Show, Eq, Generic)

instance ToJSON TodoStatus where
  toJSON Active    = "active"
  toJSON Completed = "completed"

instance FromJSON TodoStatus where
  parseJSON = withText "TodoStatus" $ \t ->
    case t of
      "active"    -> return Active
      "completed" -> return Completed
      _           -> fail "Invalid status"

-- | TODOアイテム
data TodoItem = TodoItem
  { todoId        :: TodoId
  , todoTitle     :: Text
  , todoStatus    :: TodoStatus
  , todoCreatedAt :: Text
  } deriving (Show, Eq, Generic)

instance ToJSON TodoItem where
  toJSON item = toJSON
    [ ("id"       , toJSON (todoId item))
    , ("title"    , toJSON (todoTitle item))
    , ("status"   , toJSON (todoStatus item))
    , ("createdAt", toJSON (todoCreatedAt item))
    ]

instance FromJSON TodoItem

-- | 新しいTODO作成リクエスト
data NewTodoRequest = NewTodoRequest
  { newTitle :: Text
  } deriving (Show, Eq, Generic)

instance FromJSON NewTodoRequest where
  parseJSON = withObject "NewTodoRequest" $ \o ->
    NewTodoRequest <$> o .: "title"

instance ToJSON NewTodoRequest

-- | TODO更新リクエスト
data UpdateTodoRequest = UpdateTodoRequest
  { updateTitle  :: Maybe Text
  , updateStatus :: Maybe TodoStatus
  } deriving (Show, Eq, Generic)

instance FromJSON UpdateTodoRequest where
  parseJSON = withObject "UpdateTodoRequest" $ \o ->
    UpdateTodoRequest
      <$> o .:? "title"
      <*> o .:? "status"

instance ToJSON UpdateTodoRequest
