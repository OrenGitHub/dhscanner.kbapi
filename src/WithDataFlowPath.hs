{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DeriveAnyClass #-}

module WithDataFlowPath

where

-- general imports
import GHC.Generics
import Data.Aeson

-- project imports
import Location
import Common

data Features
   = Features
     {
        from :: Location,
        to :: Location,
        maxNumIntraProceduralEdges :: Word,
        maxNumInterProceduralEdges :: Word
     }
     deriving ( Show, Eq, Ord, Generic, ToJSON, FromJSON )

-- |
--
-- * The path visits locations from 'from' ( first ) to 'to' ( last ).
--
-- * When 'to' writes to a database and the path reaches the value of
--   one of its columns, the knowledge base says which models and columns
--   the value may be stored in ( 'DBWriteDataFlowPath' ), e.g.
--   @Post::where( 'id', $id )->update( [ 'title' => $title ] )@
--   stores @$title@ in model @Post@, column @title@. A write whose model
--   is a value ( @$class::create( $values )@, with @$class@ one of several
--   @X::class@ ) may store it in each of those models.
--
data Content
   = NoDataFlowPath
   | PlainDataFlowPath PlainDataFlowContent
   | DBWriteDataFlowPath DBWriteDataFlowContent
   deriving ( Show, Eq, Ord, Generic, ToJSON, FromJSON )

data PlainDataFlowContent
   = PlainDataFlowContent
     {
         plainDataFlowPath :: [ Location ]
     }
     deriving ( Show, Eq, Ord, Generic, ToJSON, FromJSON )

data DBWriteDataFlowContent
   = DBWriteDataFlowContent
     {
         dbColumns :: [ DBColumn ],
         dbWriteDataFlowPath :: [ Location ]
     }
     deriving ( Show, Eq, Ord, Generic, ToJSON, FromJSON )

-- | A column of a 1st party model, spelled as 'WithDBReads.Features' takes it.
data DBColumn
   = DBColumn
     {
         model :: Model,
         column :: Column
     }
     deriving ( Show, Eq, Ord, Generic, ToJSON, FromJSON )
