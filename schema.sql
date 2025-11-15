-- =============================================
--  SCHEMA
-- =============================================

DROP ALL OBJECTS;

-- =============================================
-- DROP EVERYTHING
-- =============================================

DROP VIEW IF EXISTS BooksWithPublisher;

DROP ALIAS IF EXISTS books_of_a_publisher;
DROP ALIAS IF EXISTS find_all_readers;
DROP ALIAS IF EXISTS find_reader;

DROP TABLE IF EXISTS BookAuthor;
DROP TABLE IF EXISTS Author;
DROP TABLE IF EXISTS Book;
DROP TABLE IF EXISTS Publisher;
DROP TABLE IF EXISTS PublisherNoPK;
DROP TABLE IF EXISTS Reader;

-- =============================================
--  TABLES
-- =============================================

CREATE TABLE Author (
  authorId INT AUTO_INCREMENT PRIMARY KEY,
  authorName VARCHAR(50) NOT NULL
);

CREATE TABLE Publisher (
  publisherId VARCHAR(2) PRIMARY KEY,
  publisherName VARCHAR(50) NOT NULL
);

CREATE TABLE Book (
  bookId INT AUTO_INCREMENT PRIMARY KEY,
  isbn VARCHAR(10) NOT NULL,
  title VARCHAR(100) NOT NULL,
  releaseDate TIMESTAMP,
  listPrice DECIMAL(6,2),
  pubId VARCHAR(2) NOT NULL,
  coverImage BLOB,
  CONSTRAINT fk_book_publisher FOREIGN KEY (pubId)
      REFERENCES Publisher (publisherId)
);

CREATE TABLE BookAuthor (
  bkId INT NOT NULL,
  arId INT NOT NULL,
  PRIMARY KEY (bkId, arId),
  FOREIGN KEY (bkId) REFERENCES Book(bookId) ON DELETE CASCADE,
  FOREIGN KEY (arId) REFERENCES Author(authorId)
);

CREATE TABLE PublisherNoPK (
  publisherId VARCHAR(2) NOT NULL,
  publisherName VARCHAR(50) NOT NULL
);

CREATE TABLE Reader (
  name VARCHAR(50) NOT NULL,
  readerId VARCHAR(10) PRIMARY KEY,
  birthday DATE,
  married BOOLEAN DEFAULT FALSE,
  maxAllowed INT NOT NULL,
  email VARCHAR(50) NOT NULL
);

-- =============================================
--  VIEWS
-- =============================================

CREATE VIEW BooksWithPublisher AS
SELECT
  b.bookId,
  b.isbn,
  b.title,
  b.releaseDate,
  b.listPrice,
  b.coverImage,
  p.publisherName
FROM Book b
JOIN Publisher p ON b.pubId = p.publisherId;

-- =============================================
--  STORED PROCEDURES
-- =============================================

CREATE ALIAS books_of_a_publisher AS $$
ResultSet booksOfPublisher(Connection conn, String pubId) throws SQLException {
    PreparedStatement ps = conn.prepareStatement(
        "SELECT bookId, isbn, title, releaseDate, listPrice, pubId " +
        "FROM Book WHERE pubId = ?");
    ps.setString(1, pubId);
    return ps.executeQuery();
}
$$;

CREATE ALIAS find_all_readers AS $$
ResultSet find_all_readers(Connection conn) throws SQLException {
    return conn.createStatement().executeQuery("SELECT * FROM Reader");
}
$$;

CREATE ALIAS find_reader AS $$
ResultSet find_reader(Connection conn, String readerId) throws SQLException {
    PreparedStatement ps = conn.prepareStatement(
        "SELECT * FROM Reader WHERE readerId = ?");
    ps.setString(1, readerId);
    return ps.executeQuery();
}
$$;

-- =============================================
-- END OF SCRIPT
-- =============================================
