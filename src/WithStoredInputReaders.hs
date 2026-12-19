{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DeriveAnyClass #-}

module WithStoredInputReaders

where

-- general imports
import GHC.Generics
import Data.Aeson

-- project imports
import Location
import WithDataFlowPath ( DBColumn )
import WithControlFlowReachableSinks ( Sink )

-- |
--
-- * The endpoints that read back user input stored in one of 'dbColumns'
--   and pass what they read to a sink : the read side of a stored ( second
--   order ) taint finding, found without naming the endpoint.
--
-- * 'dbColumns' are spelled as a 'WithDataFlowPath.DBWriteDataFlowPath'
--   reports them ( its 'WithDataFlowPath.dbColumns' ) : ask this query
--   after an endpoint was found to store user input there. A column @*@
--   ( a write of a whole row ) matches a read of any column of its model,
--   and a read of every column matches any column.
--
-- * A read counts when the value it returns reaches a sink call of the
--   callable that contains it ( a file operation, an open redirect, an
--   outbound request, a SQL query ), and an endpoint reaches that callable
--   within 'maxNumInterProceduralHops' calls ( @0@ : the endpoint itself ).
--   At most 'maxNumMatches' matches.
--
-- Code snippet ( PHP, Laravel ):
--
-- @
-- public function store( Request $request ) {                       \/\/ the writer
--     Post::create( $request->all() );
-- }
-- public function ping( Post $post ) {                               \/\/ a reader
--     Http::get( $post->callback_url );
-- }
-- @
--
-- With 'dbColumns' = @[ Post.* ]@ ( from the writer's data flow path ), the
-- match is the endpoint @ping@, the read @$post->callback_url@ and the sink
-- @Http::get( .. )@.
--
data Features
   = Features
     {
        dbColumns :: [ DBColumn ],
        maxNumInterProceduralHops :: Word,
        maxNumMatches :: Word
     }
     deriving ( Show, Eq, Ord, Generic, ToJSON, FromJSON )

data Content
   = Content
     {
        total :: Word,
        matches :: [ Match ]
     }
     deriving ( Show, Eq, Ord, Generic, ToJSON, FromJSON )

-- |
--
-- * 'endpoint' : the reading endpoint's handler location.
--
-- * 'dbRead' : the read, whose value holds the column 'dbColumn' ; the
--   @from@ of a 'WithDataFlowPath.Features' query towards 'sink'.
--
-- * 'sink' : the sink call the read value reaches, of kind 'sinkKind'.
--
-- * 'endpointToDBRead' : the call sites from 'endpoint' down to the
--   callable that holds 'dbRead', 'endpoint' side first ; @[]@ when
--   'endpoint' contains it.
--
data Match
   = Match
     {
        endpoint :: Location,
        dbColumn :: DBColumn,
        dbRead :: Location,
        sink :: Location,
        sinkKind :: Sink,
        endpointToDBRead :: [ Location ]
     }
     deriving ( Show, Eq, Ord, Generic, ToJSON, FromJSON )
