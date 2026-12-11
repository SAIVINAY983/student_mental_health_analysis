function notFoundHandler(req, res) {
  res.status(404).json({
    success: false,
    error: {
      message: `Route not found: ${req.method} ${req.originalUrl}`,
    },
  });
}

function errorHandler(err, req, res, next) {
  const statusCode = err.statusCode || 500;
  const isServerError = statusCode >= 500;

  if (isServerError) {
    console.error('[API Error]', err.message);
  }

  res.status(statusCode).json({
    success: false,
    error: {
      message: isServerError
        ? 'An internal server error occurred while querying analytics data.'
        : err.message,
    },
  });
}

module.exports = { notFoundHandler, errorHandler };
