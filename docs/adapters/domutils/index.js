// The patched domutils (4.x) dropped these seven functions, which the cheerio, cheerio-select and css-select that
// Docusaurus asks for still call. They come back here; everything else is the patched version's. Why: decision 128.
export * from 'domutils-4';
export { hasChildren, isCDATA, isComment, isDocument, isTag, isText } from 'domhandler';
export const findOneChild = (test, nodes) => nodes.find(test);
