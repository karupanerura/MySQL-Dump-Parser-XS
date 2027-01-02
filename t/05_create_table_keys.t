use strict;
use warnings;
use Test::More;

use MySQL::Dump::Parser::XS;

my $parser = MySQL::Dump::Parser::XS->new;
$parser->parse($_) while <DATA>;

is_deeply [sort $parser->tables], [qw/child parent/], 'tables';
is_deeply [$parser->columns('parent')], [qw/id name body point/], 'index definitions are not columns';
is_deeply [$parser->columns('child')], [qw/id parent_id qty/], 'constraint definitions are not columns';

done_testing;

__DATA__
CREATE TABLE `parent` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `body` text,
  `point` point NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  KEY `name_idx` (`name`),
  FULLTEXT KEY `body_ft` (`body`),
  SPATIAL KEY `point_sp` (`point`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE `child` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `parent_id` int(11) NOT NULL,
  `qty` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `parent_id` (`parent_id`),
  CONSTRAINT `child_ibfk_1` FOREIGN KEY (`parent_id`) REFERENCES `parent` (`id`) ON DELETE CASCADE,
  CONSTRAINT `CONSTRAINT_1` CHECK (`qty` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
