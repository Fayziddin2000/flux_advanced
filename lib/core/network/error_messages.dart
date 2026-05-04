String translateErrorMessage(String fallback, {String? code}) {
  if (code == null) return fallback;
  return _codeToMessage[code] ?? fallback;
}

const Map<String, String> _codeToMessage = {
  'INVALID_CREDENTIALS': 'Phone number or code is incorrect.',
  'TOO_MANY_REQUESTS': 'Too many attempts. Please try again later.',
  'UNAUTHORIZED': 'Session expired. Please sign in again.',
};
